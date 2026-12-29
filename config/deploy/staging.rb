# Тестове середовище: http://192.168.56.40:8080
set :port, 8080

server "192.168.56.40",
  user: "deploy",
  roles: %w[app web db],
  ssh_options: { keys: ["~/.ssh/id_rsa"], keys_only: true, config: false }
