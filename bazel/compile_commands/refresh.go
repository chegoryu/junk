package main

import (
	"context"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

const (
	outputGroupName = "compile_commands_fragments"
)

type compileCommandEntry struct {
	Arguments   []string `json:"arguments"`
	Directory   string   `json:"directory"`
	File        string   `json:"file"`
	BazelConfig string   `json:"_bazel_config,omitempty"`
}

type bepFileSetRef struct {
	ID string `json:"id"`
}

type bepFile struct {
	Name       string   `json:"name"`
	URI        string   `json:"uri"`
	PathPrefix []string `json:"pathPrefix"`
}

type bepNamedSetOfFiles struct {
	Files    []bepFile       `json:"files"`
	FileSets []bepFileSetRef `json:"fileSets"`
}

type bepOutputGroup struct {
	Name     string          `json:"name"`
	FileSets []bepFileSetRef `json:"fileSets"`
}

type bepCompleted struct {
	Success     bool             `json:"success"`
	OutputGroup []bepOutputGroup `json:"outputGroup"`
}

type bepID struct {
	NamedSet *bepFileSetRef `json:"namedSet,omitempty"`
}

type bepEvent struct {
	ID              bepID               `json:"id"`
	NamedSetOfFiles *bepNamedSetOfFiles `json:"namedSetOfFiles,omitempty"`
	Completed       *bepCompleted       `json:"completed,omitempty"`
}

func main() {
	outputPath := flag.String("output", "compile_commands.json", "output file path; if relative, resolved against the workspace")
	flag.Parse()

	if err := run(*outputPath); err != nil {
		fmt.Fprintf(os.Stderr, "refresh_compile_commands: %v\n", err)
		os.Exit(1)
	}
}

func run(outputPath string) error {
	workspace, err := resolveWorkspace()
	if err != nil {
		return fmt.Errorf("resolving workspace: %w", err)
	}

	if !filepath.IsAbs(outputPath) {
		outputPath = filepath.Join(workspace, outputPath)
	}

	bepFile, err := os.CreateTemp("", "compile_commands_bep_*.json")
	if err != nil {
		return fmt.Errorf("creating temp BEP file: %w", err)
	}
	bepPath := bepFile.Name()
	bepFile.Close()
	defer os.Remove(bepPath)

	targetsFile, err := os.CreateTemp("", "compile_commands_targets_*.txt")
	if err != nil {
		return fmt.Errorf("creating temp targets file: %w", err)
	}
	targetsPath := targetsFile.Name()
	targetsFile.Close()
	defer os.Remove(targetsPath)

	if err := runBazelQuery(workspace, targetsPath); err != nil {
		return fmt.Errorf("bazel query failed: %w", err)
	}

	if err := runBazelBuild(workspace, targetsPath, bepPath); err != nil {
		return fmt.Errorf("bazel build failed: %w", err)
	}

	execRoot, err := bazelInfo(workspace, "execution_root")
	if err != nil {
		return fmt.Errorf("looking up execution_root: %w", err)
	}

	fragments, err := collectFragmentsFromBEP(bepPath, execRoot)
	if err != nil {
		return fmt.Errorf("reading BEP: %w", err)
	}

	entries, err := mergeFragments(fragments, execRoot)
	if err != nil {
		return fmt.Errorf("merging fragments: %w", err)
	}

	if err := writeJSON(outputPath, entries); err != nil {
		return fmt.Errorf("writing output: %w", err)
	}

	return nil
}

func resolveWorkspace() (string, error) {
	if ws := os.Getenv("BUILD_WORKSPACE_DIRECTORY"); ws != "" {
		return ws, nil
	}
	cwd, err := os.Getwd()
	if err != nil {
		return "", fmt.Errorf("getting cwd: %w", err)
	}
	return cwd, nil
}

func runBazelQuery(workspace, targetsPath string) error {
	f, err := os.Create(targetsPath)
	if err != nil {
		return fmt.Errorf("opening targets file: %w", err)
	}
	defer f.Close()

	cmd := exec.CommandContext(context.Background(), "bazel", "query", `kind("cc_library|cc_binary|cc_test", //...)`, "--output=label")
	cmd.Dir = workspace
	cmd.Stdout = f
	cmd.Stderr = os.Stderr
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("running bazel query: %w", err)
	}
	return nil
}

func runBazelBuild(workspace, targetsPath, bepPath string) error {
	args := []string{
		"build",
		"--target_pattern_file=" + targetsPath,
		"--aspects=//bazel/compile_commands:aspect.bzl%compile_commands_aspect,//bazel/compile_commands:genfiles_aspect.bzl%generated_cc_files_aspect",
		"--output_groups=" + outputGroupName + ",compile_commands_generated_files",
		"--build_event_json_file=" + bepPath,
		"--skip_incompatible_explicit_targets",
	}

	cmd := exec.CommandContext(context.Background(), "bazel", args...)
	cmd.Dir = workspace
	cmd.Stdout = os.Stderr
	cmd.Stderr = os.Stderr
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("running bazel build: %w", err)
	}
	return nil
}

func bazelInfo(workspace, key string) (string, error) {
	cmd := exec.CommandContext(context.Background(), "bazel", "info", key)
	cmd.Dir = workspace
	cmd.Stderr = os.Stderr
	out, err := cmd.Output()
	if err != nil {
		return "", fmt.Errorf("running bazel info %s: %w", key, err)
	}
	return strings.TrimSpace(string(out)), nil
}

func collectFragmentsFromBEP(bepPath, execRoot string) ([]string, error) {
	f, err := os.Open(bepPath)
	if err != nil {
		return nil, fmt.Errorf("opening BEP file: %w", err)
	}
	defer f.Close()

	namedSets := make(map[string]*bepNamedSetOfFiles)
	var rootIDs []string

	dec := json.NewDecoder(f)
	for {
		var ev bepEvent
		if err := dec.Decode(&ev); err != nil {
			if errors.Is(err, io.EOF) {
				break
			}
			return nil, fmt.Errorf("decoding BEP event: %w", err)
		}

		if ev.ID.NamedSet != nil && ev.NamedSetOfFiles != nil {
			namedSets[ev.ID.NamedSet.ID] = ev.NamedSetOfFiles
		}

		if ev.Completed == nil {
			continue
		}

		for _, group := range ev.Completed.OutputGroup {
			if group.Name != outputGroupName {
				continue
			}
			for _, fs := range group.FileSets {
				rootIDs = append(rootIDs, fs.ID)
			}
		}
	}

	seenSet := make(map[string]bool)
	seenPath := make(map[string]bool)
	var paths []string

	var visit func(id string)
	visit = func(id string) {
		if seenSet[id] {
			return
		}
		seenSet[id] = true
		ns, ok := namedSets[id]
		if !ok {
			return
		}
		for _, file := range ns.Files {
			p := resolveBEPFilePath(file, execRoot)
			if p == "" || seenPath[p] {
				continue
			}

			seenPath[p] = true
			paths = append(paths, p)
		}

		for _, child := range ns.FileSets {
			visit(child.ID)
		}
	}
	for _, id := range rootIDs {
		visit(id)
	}
	return paths, nil
}

func resolveBEPFilePath(file bepFile, execroot string) string {
	if after, ok := strings.CutPrefix(file.URI, "file://"); ok {
		return after
	}
	parts := append([]string{execroot}, file.PathPrefix...)
	parts = append(parts, file.Name)
	return filepath.Join(parts...)
}

func mergeFragments(paths []string, execRoot string) ([]compileCommandEntry, error) {
	byFile := make(map[string]compileCommandEntry)
	for _, p := range paths {
		data, err := os.ReadFile(p)
		if err != nil {
			return nil, fmt.Errorf("reading fragment %s: %w", p, err)
		}

		var entries []compileCommandEntry
		if err := json.Unmarshal(data, &entries); err != nil {
			return nil, fmt.Errorf("parsing fragment %s: %w", p, err)
		}

		for _, e := range entries {
			if e.Directory == "__BAZEL_EXECROOT__" {
				e.Directory = execRoot
			}
			rewriteExternalIncludePaths(e.Arguments)
			prev, exists := byFile[e.File]
			if exists && (isPrimaryConfig(prev.BazelConfig) || !isPrimaryConfig(e.BazelConfig)) {
				continue
			}
			byFile[e.File] = e
		}
	}

	merged := make([]compileCommandEntry, 0, len(byFile))
	for _, e := range byFile {
		e.BazelConfig = ""
		merged = append(merged, e)
	}
	return merged, nil
}

func isPrimaryConfig(config string) bool {
	return !strings.Contains(config, "-ST-")
}

func rewriteExternalIncludePaths(args []string) {
	for i, arg := range args {
		if strings.HasPrefix(arg, "external/") {
			args[i] = "../../" + args[i]
		}
	}
}

func writeJSON(path string, entries []compileCommandEntry) error {
	data, err := json.MarshalIndent(entries, "", "  ")
	if err != nil {
		return fmt.Errorf("marshaling entries: %w", err)
	}
	data = append(data, '\n')
	if err := os.WriteFile(path, data, 0o644); err != nil {
		return fmt.Errorf("writing %s: %w", path, err)
	}
	return nil
}
