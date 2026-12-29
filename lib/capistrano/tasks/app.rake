namespace :app do
  desc "Перезапустити застосунок"
  task :restart do
    on roles(:app) do
      execute :sudo, :systemctl, "restart", fetch(:service)
    end
  end

  desc "Перевірити, що застосунок відповідає"
  task :check do
    on roles(:web) do
      url = "http://127.0.0.1:#{fetch(:port)}/health/"
      answer = capture(:curl, "-sf", "--retry", "10", "--retry-delay", "1", "--retry-all-errors", url)
      info "Застосунок працює: #{answer}"
    end
  end

  desc "Видалити версію, розгортання якої не завершилося"
  task :discard do
    on roles(:app) do
      active = capture(:readlink, "-f", current_path, "||", "true").strip
      if test("[ -d #{release_path} ]") && active != release_path.to_s
        execute :rm, "-rf", release_path
        info "Недороблену версію видалено, працює попередня"
      end
    end
  end
end
