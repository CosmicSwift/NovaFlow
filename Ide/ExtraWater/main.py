import tkinter as tk
from tkinter import ttk, filedialog, messagebox
import subprocess
import os
import re
import json

class ExtraWaterIDE:
    def __init__(self, root):
        self.root = root
        self.root.title("ExtraWater IDE - NovaFlow Environment")
        self.root.geometry("1200x800")
        self.current_file = None
        self.theme = {
            "bg": "#0d1b2a",
            "fg": "#e0e1dd",
            "sidebar": "#1b263b",
            "accent": "#00b4d8",
            "keyword": "#48cae4",
            "directive": "#90e0ef",
            "string": "#ade8f4",
            "comment": "#778da9",
            "cursor": "#ffffff"
        }
        self._setup_styles()
        self._build_menu()
        self._build_layout()
        self._bind_events()
        self.update_line_numbers()

    def _setup_styles(self):
        self.root.configure(bg=self.theme["bg"])
        style = ttk.Style()
        style.theme_use("clam")
        style.configure("TFrame", background=self.theme["bg"])
        style.configure("Sidebar.TFrame", background=self.theme["sidebar"])
        style.configure("TButton", background=self.theme["accent"], foreground="#000000", font=("Consolas", 10, "bold"))
        style.configure("TLabel", background=self.theme["sidebar"], foreground=self.theme["fg"], font=("Consolas", 10))

    def _build_menu(self):
        menubar = tk.Menu(self.root, bg=self.theme["sidebar"], fg=self.theme["fg"])
        file_menu = tk.Menu(menubar, tearoff=0, bg=self.theme["sidebar"], fg=self.theme["fg"])
        file_menu.add_command(label="New .nf File", command=self.new_file, accelerator="Ctrl+N")
        file_menu.add_command(label="Open File...", command=self.open_file, accelerator="Ctrl+O")
        file_menu.add_command(label="Save", command=self.save_file, accelerator="Ctrl+S")
        file_menu.add_separator()
        file_menu.add_command(label="Exit", command=self.root.quit)
        menubar.add_cascade(label="File", menu=file_menu)

        run_menu = tk.Menu(menubar, tearoff=0, bg=self.theme["sidebar"], fg=self.theme["fg"])
        run_menu.add_command(label="Validate Syntax (C++ Core)", command=self.validate_code, accelerator="F4")
        run_menu.add_command(label="Run NovaFlow Script", command=self.run_code, accelerator="F5")
        menubar.add_cascade(label="Build & Run", menu=run_menu)
        self.root.config(menu=menubar)

    def _build_layout(self):
        toolbar = ttk.Frame(self.root, style="Sidebar.TFrame", padding=5)
        toolbar.pack(side=tk.TOP, fill=tk.X)
        ttk.Button(toolbar, text="New", command=self.new_file).pack(side=tk.LEFT, padx=3)
        ttk.Button(toolbar, text="Open", command=self.open_file).pack(side=tk.LEFT, padx=3)
        ttk.Button(toolbar, text="Save", command=self.save_file).pack(side=tk.LEFT, padx=3)
        ttk.Button(toolbar, text="Validate", command=self.validate_code).pack(side=tk.LEFT, padx=12)
        ttk.Button(toolbar, text="Run .nf", command=self.run_code).pack(side=tk.LEFT, padx=3)

        main_pane = tk.PanedWindow(self.root, orient=tk.HORIZONTAL, bg=self.theme["bg"], sashwidth=4)
        main_pane.pack(fill=tk.BOTH, expand=True)

        sidebar = ttk.Frame(main_pane, style="Sidebar.TFrame", width=220)
        ttk.Label(sidebar, text="WORKSPACE EXPLORER").pack(pady=8, padx=10, anchor="w")
        self.file_list = tk.Listbox(sidebar, bg=self.theme["sidebar"], fg=self.theme["fg"], borderwidth=0, highlightthickness=0, font=("Consolas", 10))
        self.file_list.pack(fill=tk.BOTH, expand=True, padx=10, pady=5)
        self._refresh_explorer()
        main_pane.add(sidebar)

        right_pane = tk.PanedWindow(main_pane, orient=tk.VERTICAL, bg=self.theme["bg"], sashwidth=4)
        main_pane.add(right_pane)

        editor_frame = ttk.Frame(right_pane)
        self.line_numbers = tk.Text(editor_frame, width=5, padx=5, takefocus=0, border=0, background=self.theme["sidebar"], foreground=self.theme["comment"], state="disabled", font=("Consolas", 12))
        self.line_numbers.pack(side=tk.LEFT, fill=tk.Y)

        self.editor = tk.Text(editor_frame, wrap=tk.NONE, undo=True, bg=self.theme["bg"], fg=self.theme["fg"], insertbackground=self.theme["cursor"], font=("Consolas", 12), border=0, padx=8, pady=5)
        self.editor.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        right_pane.add(editor_frame, height=520)

        console_frame = ttk.Frame(right_pane, style="Sidebar.TFrame")
        ttk.Label(console_frame, text="EXTRAWATER OUTPUT CONSOLE").pack(anchor="w", padx=8, pady=4)
        self.console = tk.Text(console_frame, height=10, bg="#08121c", fg="#90e0ef", font=("Consolas", 10), border=0, padx=8, pady=5, state="disabled")
        self.console.pack(fill=tk.BOTH, expand=True)
        right_pane.add(console_frame)

        self.status_bar = ttk.Label(self.root, text="Ready | NovaFlow v2.4 | ExtraWater Engine", style="Sidebar.TFrame", padding=4)
        self.status_bar.pack(side=tk.BOTTOM, fill=tk.X)
        self._configure_tags()

    def _configure_tags(self):
        self.editor.tag_configure("keyword", foreground=self.theme["keyword"], font=("Consolas", 12, "bold"))
        self.editor.tag_configure("directive", foreground=self.theme["directive"], font=("Consolas", 12, "italic"))
        self.editor.tag_configure("string", foreground=self.theme["string"])
        self.editor.tag_configure("comment", foreground=self.theme["comment"])

    def _bind_events(self):
        self.editor.bind("<KeyRelease>", self._on_key_release)
        self.editor.bind("<MouseWheel>", lambda e: self.update_line_numbers())
        self.file_list.bind("<Double-1>", self._on_explorer_select)
        self.root.bind("<Control-n>", lambda e: self.new_file())
        self.root.bind("<Control-o>", lambda e: self.open_file())
        self.root.bind("<Control-s>", lambda e: self.save_file())
        self.root.bind("<F4>", lambda e: self.validate_code())
        self.root.bind("<F5>", lambda e: self.run_code())

    def _on_key_release(self, event=None):
        self.update_line_numbers()
        self.highlight_syntax()

    def update_line_numbers(self):
        lines = self.editor.get("1.0", tk.END).split("\n")
        line_text = "\n".join(str(i) for i in range(1, len(lines)))
        self.line_numbers.config(state="normal")
        self.line_numbers.delete("1.0", tk.END)
        self.line_numbers.insert("1.0", line_text)
        self.line_numbers.config(state="disabled")

    def highlight_syntax(self):
        for tag in ["keyword", "directive", "string", "comment"]:
            self.editor.tag_remove(tag, "1.0", tk.END)
        content = self.editor.get("1.0", tk.END)
        patterns = {
            "keyword": r"\b(flow|stream|node|emit|xor|sink|pipe|fn|let|return|if|else)\b",
            "directive": r"@[a-zA-Z_][a-zA-Z0-9_]*",
            "string": r"\".*?\"",
            "comment": r"//.*"
        }
        for tag, pattern in patterns.items():
            for match in re.finditer(pattern, content):
                start = f"1.0+{match.start()}c"
                end = f"1.0+{match.end()}c"
                self.editor.tag_add(tag, start, end)

    def _refresh_explorer(self):
        self.file_list.delete(0, tk.END)
        for fname in sorted(os.listdir(".")):
            if fname.endswith((".nf", ".datflow", ".nfon")):
                self.file_list.insert(tk.END, fname)

    def _on_explorer_select(self, event):
        selection = self.file_list.curselection()
        if selection:
            fname = self.file_list.get(selection[0])
            self._load_path(fname)

    def _load_path(self, path):
        with open(path, "r", encoding="utf-8") as f:
            self.editor.delete("1.0", tk.END)
            self.editor.insert("1.0", f.read())
        self.current_file = path
        self.status_bar.config(text=f"Editing: {path}")
        self._on_key_release()

    def new_file(self):
        self.editor.delete("1.0", tk.END)
        self.editor.insert("1.0", "@nova_version 2.4\n\nflow main_stream {\n    emit \"ExtraWater Initialized\"\n}\n")
        self.current_file = None
        self._on_key_release()

    def open_file(self):
        path = filedialog.askopenfilename(filetypes=[("NovaFlow Files", "*.nf *.datflow *.nfon"), ("All Files", "*.*")])
        if path:
            self._load_path(path)

    def save_file(self):
        if not self.current_file:
            path = filedialog.asksaveasfilename(defaultextension=".nf", filetypes=[("NovaFlow Script", "*.nf"), ("DataFlow", "*.datflow")])
            if not path:
                return
            self.current_file = path
        with open(self.current_file, "w", encoding="utf-8") as f:
            f.write(self.editor.get("1.0", tk.END).rstrip() + "\n")
        self._refresh_explorer()
        self.log_console(f"[SAVED] {self.current_file}")

    def log_console(self, message):
        self.console.config(state="normal")
        self.console.insert(tk.END, message + "\n")
        self.console.see(tk.END)
        self.console.config(state="disabled")

    def validate_code(self):
        self.save_file()
        if not self.current_file:
            return
        if os.path.exists("./extrawater_core"):
            res = subprocess.run(["./extrawater_core", "--check", self.current_file], capture_output=True, text=True)
            self.log_console(res.stdout.strip() or res.stderr.strip())
        else:
            self.log_console("[WARN] C++ core binary './extrawater_core' not found. Compile extrawater_core.cpp first.")

    def run_code(self):
        self.save_file()
        if not self.current_file:
            return
        if os.path.exists("./extrawater_core"):
            res = subprocess.run(["./extrawater_core", "--run", self.current_file], capture_output=True, text=True)
            self.log_console(res.stdout.strip() or res.stderr.strip())
else:
      self.log_console(f"[SIMULATED RUN] Executing {self.current_file}...")
if name == "main":
root = tk.Tk()
app = ExtraWaterIDE(root)
root.mainloop()
