std = "luajit"
max_line_length = 130
-- wrk calls these functions.
files["load"] = { globals = { "wrk", "request", "done" } }
