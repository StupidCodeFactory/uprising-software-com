FactoryBot.define do
  factory :newsletter_subscriber do
    email { Faker::Internet.email }
    status { 'active' }
    utm_params { {} }
    
    trait :active do
      status { 'active' }
    end
    
    trait :unsubscribed do
      status { 'unsubscribed' }
    end
    
    trait :with_utm_params do
      utm_params do
        {
          'utm_source' => 'blog',
          'utm_medium' => 'content',
          'utm_campaign' => 'newsletter_signup'
        }
      end
    end
  end
end