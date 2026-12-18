// Run with go run tests/operations.go. Only the temporary lock trusts this fake pant.
package main

import (
	"crypto/sha256"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
)

func must(err error) {
	if err != nil {
		panic(err)
	}
}

const item = "/资料/a b.pdf"

func fake(args []string) {
	if args[0] == "meta" {
		switch args[1] {
		case item, "/archive/taken", "/资料/taken":
			fmt.Println("类型 文件")
			return
		case "/archive", "/", "/资料":
			fmt.Println("类型  目录")
			return
		case "/资料/network":
			fmt.Fprintln(os.Stderr, "timeout")
			os.Exit(1)
		}
		if _, err := os.Stat("called"); err == nil && (args[1] == "/archive/a b.pdf" || args[1] == "/资料/new.pdf") {
			fmt.Println("类型 文件")
			return
		}
		fmt.Fprintln(os.Stderr, "原因: 代码: 31066, 消息: 文件或目录不存在")
		os.Exit(1)
	}
	must(os.WriteFile("called", []byte(strings.Join(args, "|")), 0600))
}
func main() {
	if os.Getenv("MOCK_PANT_CHILD") == "1" {
		fake(os.Args[1:])
		return
	}
	tmp, err := os.MkdirTemp("", "skill-test-")
	must(err)
	defer os.RemoveAll(tmp)
	key := runtime.GOOS + "-" + runtime.GOARCH
	name, script := "pant", "pan.sh"
	shell := []string{"sh"}
	if runtime.GOOS == "windows" {
		must(os.Unsetenv("PSModulePath"))
		name, script = "pant.exe", "pan.ps1"
		shell = []string{"powershell.exe", "-NoProfile", "-File"}
	}
	data, err := os.ReadFile(filepath.Join("skills", "baidu-netdisk", "scripts", script))
	must(err)
	must(os.WriteFile(filepath.Join(tmp, script), data, 0600))
	exe, err := os.Executable()
	must(err)
	bin, err := os.ReadFile(exe)
	must(err)
	folder := filepath.Join(tmp, "v5.0.1", key)
	must(os.MkdirAll(folder, 0700))
	must(os.WriteFile(filepath.Join(folder, name), bin, 0700))
	lock := fmt.Sprintf("%s unused %x pant-v5.0.1-%s/%s\n", key, sha256.Sum256(bin), key, name)
	must(os.WriteFile(filepath.Join(tmp, "pant.lock"), []byte(lock), 0600))
	must(os.Setenv("BAIDU_SKILL_CACHE", tmp))
	must(os.Setenv("PANT_CONFIG_DIR", filepath.Join(tmp, "config")))
	must(os.Setenv("MOCK_PANT_CHILD", "1"))
	check := func(want string, args ...string) {
		file := filepath.Join(tmp, "called")
		if err := os.Remove(file); err != nil && !os.IsNotExist(err) {
			panic(err)
		}
		cmd := exec.Command(shell[0], append(append(shell[1:], filepath.Join(tmp, script)), args...)...)
		cmd.Dir = tmp
		out, err := cmd.CombinedOutput()
		got, _ := os.ReadFile(file)
		if (err != nil) != (want == "") || string(got) != want {
			panic(fmt.Sprintf("%q expected %q got %q, error %v: %s", args, want, got, err, out))
		}
		fmt.Println("PASS", args)
	}
	check("search|-r|--path=/资料|a b", "search", "/资料", "a b")
	check("mv|"+item+"|/archive", "move", item, "/archive")
	check("cp|"+item+"|/archive", "copy", item, "/archive")
	check("rename|"+item+"|/资料/new.pdf", "rename", item, "new.pdf")
	check("rm|"+item, "delete", item, "CONFIRM")
	check("share|set|--period|7|"+item, "share", item, "7", "CONFIRM")
	check("share|cancel|123", "unshare", "123", "CONFIRM")
	check("", "delete", item)
	check("", "delete", "/", "CONFIRM")
	check("", "delete", "/资料/*", "CONFIRM")
	check("", "delete", "/资料/../abc", "CONFIRM")
	check("", "share", item, "0", "CONFIRM")
	check("", "share", item, "7")
	check("", "rename", item, "../new")
	check("", "rename", item, "taken")
	check("", "rename", item, "network")
	check("", "move", item, "/missing")
	check("", "copy", item, "/资料")
	check("", "move", "/资料/taken", "/archive")
}
