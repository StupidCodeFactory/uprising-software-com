FactoryBot.define do
  factory :inquiry do
    name { Faker::Name.name }
    company { Faker::Company.name }
    email { Faker::Internet.email }
    phone { Faker::PhoneNumber.phone_number }
    project_type { ['MVP Development', 'AI Development', 'Code Modernization', 'Performance Optimization'].sample }
    budget_range { ['< $25k', '$25k - $50k', '$50k - $100k', '$100k - $250k', '$250k+'].sample }
    message { "We need help with #{project_type.downcase}. #{Faker::Lorem.paragraph}" }
    status { 'new' }
    ip_address { Faker::Internet.ip_v4_address }
    utm_params { {} }
    
    trait :new do
      status { 'new' }
    end
    
    trait :contacted do
      status { 'contacted' }
    end
    
    trait :qualified do
      status { 'qualified' }
    end
    
    trait :closed do
      status { 'closed' }
    end
    
    trait :with_utm_params do
      utm_params do
        {
          'utm_source' => 'google',
          'utm_medium' => 'cpc',
          'utm_campaign' => 'ai_development',
          'utm_term' => 'ai+software+development',
          'utm_content' => 'landing_page_cta'
        }
      end
    end
  end
end