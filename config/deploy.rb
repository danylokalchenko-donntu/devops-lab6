# Спільні налаштування для всіх середовищ
lock "~> 3.17"

set :application, "devops-lab6"
set :repo_url, "https://github.com/danylokalchenko-donntu/devops-lab6.git"
set :branch, ENV.fetch("BRANCH", "main")

# Кожне середовище має власну папку і власну службу
set :service, -> { "#{fetch(:application)}-#{fetch(:stage)}" }
set :deploy_to, -> { "/var/www/#{fetch(:service)}" }

# Файли, спільні для всіх версій: налаштування і база даних
set :linked_files, [".env"]
set :linked_dirs, ["data"]

set :keep_releases, 5

# Порядок дій під час розгортання
after "deploy:updated", "django:install"
after "django:install", "django:test"
after "django:test", "django:backup"
after "django:backup", "django:migrate"
after "django:migrate", "django:static"

# Виконується і після розгортання, і після відкату
after "deploy:published", "app:restart"
after "app:restart", "app:check"

# Після невдалого розгортання прибираємо недороблену версію,
# щоб відкат ніколи не повернув саме її
after "deploy:failed", "app:discard"
