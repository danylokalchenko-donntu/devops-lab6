# Виконує manage.py у папці нової версії
def manage(*args)
  within release_path do
    execute "venv/bin/python", "manage.py", *args
  end
end

namespace :django do
  desc "Встановити залежності з requirements.txt"
  task :install do
    on roles(:app) do
      within release_path do
        execute :python3, "-m", "venv", "venv"
        execute "venv/bin/pip", "install", "--quiet", "-r", "requirements.txt"
      end
    end
  end

  desc "Запустити тести: якщо вони не пройдуть, розгортання зупиниться"
  task :test do
    on roles(:app) do
      manage :test
    end
  end

  desc "Зробити копію бази даних"
  task :backup do
    on roles(:db) do
      database = shared_path.join("data", "db.sqlite3")
      if test("[ -f #{database} ]")
        copy = shared_path.join("backups", "db_#{release_timestamp}.sqlite3")
        execute :sqlite3, database, "'.backup #{copy}'"
      else
        info "Бази ще немає, копіювати нічого"
      end
    end
  end

  desc "Виконати міграції бази даних"
  task :migrate do
    on roles(:db) do
      manage :migrate, "--noinput"
    end
  end

  desc "Зібрати статичні файли для Nginx"
  task :static do
    on roles(:web) do
      manage :collectstatic, "--noinput"
    end
  end
end
