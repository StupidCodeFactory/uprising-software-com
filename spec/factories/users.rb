FactoryBot.define do
  factory :user do
    email { "admin@uprisingsoftware.com" }
    name { "Admin User" }
    provider { "google_oauth2" }
    uid { "123456789" }
    
    trait :admin do
      email { "admin@uprisingsoftware.com" }
    end
    
    trait :non_admin do
      email { "user@example.com" }
    end
  end
end