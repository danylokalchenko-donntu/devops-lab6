require "erb"
require "securerandom"
require "stringio"

# Заповнює шаблон з config/templates значеннями з налаштувань
def template(name)
  text = File.read("config/templates/#{name}.erb")
  StringIO.new(ERB.new(text).result(binding))
end

desc "Одноразова підготовка сервера: папки, .env, Nginx і Gunicorn"
task :setup do
  on roles(:app) do
    service = fetch(:service)

    execute :sudo, :mkdir, "-p", shared_path.join("data"), shared_path.join("backups")
    execute :sudo, :chown, "-R", "deploy:deploy", deploy_to

    if test("[ -f #{shared_path}/.env ]")
      info ".env уже існує, не змінюю"
    else
      upload! template("env"), shared_path.join(".env").to_s
      execute :chmod, "600", shared_path.join(".env")
    end

    upload! template("nginx.conf"), "/tmp/#{service}.conf"
    execute :sudo, :mv, "/tmp/#{service}.conf", "/etc/nginx/sites-available/#{service}"
    execute :sudo, :ln, "-sf", "/etc/nginx/sites-available/#{service}", "/etc/nginx/sites-enabled/#{service}"

    upload! template("gunicorn.service"), "/tmp/#{service}.service"
    execute :sudo, :mv, "/tmp/#{service}.service", "/etc/systemd/system/#{service}.service"

    execute :sudo, :nginx, "-t"
    execute :sudo, :systemctl, "daemon-reload"
    execute :sudo, :systemctl, "enable", service
    execute :sudo, :systemctl, "reload", "nginx"
  end
end
