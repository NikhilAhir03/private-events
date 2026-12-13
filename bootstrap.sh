#!/usr/bin/env bash
# One-time setup: creates the Rails app around the files already in this
# repository, then commits the result. It removes itself when it is done.
set -euo pipefail
APP_NAME=private-events
RAILS_NEW_OPTIONS=""
COMMIT_MESSAGE="Create the private-events app with users, events and attendances"

APP_NAME="${APP_NAME:?}"
gem install rails --no-document
rails new "/tmp/gen/$APP_NAME" --skip-docker --skip-kamal --skip-thruster --skip-ci $RAILS_NEW_OPTIONS
rsync -a --ignore-existing --exclude .git "/tmp/gen/$APP_NAME/" ./
bundle install

bundle add devise
bin/rails generate devise:install
bin/rails generate devise User --skip --no-routes
git checkout -- test/fixtures/users.yml test/models/user_test.rb
sleep 1
bin/rails generate migration AddNameToUsers name:string
sleep 1
bin/rails generate migration CreateEvents title:string description:text location:string date:datetime invite_only:boolean creator:references
sleep 1
bin/rails generate migration CreateAttendances attendee:references attended_event:references
ruby setup/fix_migrations.rb
mv setup/user.rb app/models/user.rb
mv setup/routes.rb config/routes.rb
rm -r setup

bin/rails db:migrate
bin/rubocop -A || true
bin/rails db:test:prepare
bin/rails test

rm -f bootstrap.sh
git config user.name "NikhilAhir03"
git config user.email "nikhilgoziya25@gmail.com"
git add -A
git commit -m "$COMMIT_MESSAGE"
git push
