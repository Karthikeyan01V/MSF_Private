require "pty"

class MsfConsoleBridge
def initialize(cmd = "msfconsole")
@cmd = cmd
end

def start
PTY.spawn(@cmd) do |stdout_err, stdin, pid|
  Thread.new do
    stdout_err.each_line { |line| print line }
  end
  stdin.sync = true
  while (input = $stdin.gets)
    stdin.puts(input)
  end
  Process.wait(pid)
end
end
end
