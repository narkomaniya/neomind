//go:build !windows

package main

import (
	"errors"
	"os/exec"
	"runtime"
	"strings"
)

// pickFolder uses a native dialog when available (zenity/kdialog on Linux).
func pickFolder(title string) (string, error) {
	if title == "" {
		title = "Choose folder"
	}
	if runtime.GOOS == "linux" {
		if path, err := exec.LookPath("zenity"); err == nil {
			out, err := exec.Command(path, "--file-selection", "--directory", "--title="+title).Output()
			if err == nil {
				return strings.TrimSpace(string(out)), nil
			}
		}
		if path, err := exec.LookPath("kdialog"); err == nil {
			out, err := exec.Command(path, "--getexistingdirectory", "--title", title).Output()
			if err == nil {
				return strings.TrimSpace(string(out)), nil
			}
		}
	}
	return "", errors.New("folder picker is not available on this system")
}
