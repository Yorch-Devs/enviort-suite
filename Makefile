test:
	rspec --exclude-pattern "spec/system/**/*_spec.rb"

reset:
	rails db:drop db:create db:migrate db:seed

up:
	rails assets:precompile && rails s
