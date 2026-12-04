release: POSTGRES_STATEMENT_TIMEOUT=600s bundle exec rails db:chatwoot_prepare && echo $SOURCE_VERSION > .git_sha
web: bundle exec rails ip_lookup:setup && bin/rails server -p $PORT -e $RAILS_ENV
worker: bundle exec rails ip_lookup:setup && bundle exec sidekiq -C config/sidekiq.yml
# Tareas programadas (sidekiq-cron) en su propio proceso: una cola llena de IA no las detiene (2026-12-04).
scheduled: bundle exec sidekiq -C config/sidekiq.yml -q scheduled_jobs -c 5
