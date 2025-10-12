namespace :admin do
  desc "create admin"
  task create: :environment do
    User.create(email: ENV.fetch('EMAIL'))
  end
end
