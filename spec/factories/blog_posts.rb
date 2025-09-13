FactoryBot.define do
  factory :blog_post do
    title { Faker::Lorem.sentence(word_count: 3).chomp('.') }
    slug { title.parameterize }
    content { Faker::Lorem.paragraphs(number: 5).join("\n\n") }
    excerpt { Faker::Lorem.paragraph }
    category { ['ai-in-software-development', 'technical-deep-dives', 'industry-best-practices', 'client-success-stories'].sample }
    status { 'draft' }
    views_count { rand(0..5000) }
    published_at { nil }
    seo_metadata do
      {
        'meta_title' => "#{title} - Uprising Software",
        'meta_description' => excerpt,
        'meta_keywords' => 'AI development, software development, technical consulting',
        'canonical_url' => "/insights/#{slug}"
      }
    end
    
    trait :published do
      status { 'published' }
      published_at { rand(1.month.ago..Time.current) }
    end
    
    trait :draft do
      status { 'draft' }
      published_at { nil }
    end
    
    trait :ai_category do
      category { 'ai-in-software-development' }
      title { 'AI-Enhanced Development Best Practices' }
      content do
        <<~CONTENT
          # Introduction to AI-Enhanced Development

          Artificial Intelligence is revolutionizing how we build software. Here's what you need to know.

          ## Key Benefits

          * 3x faster development speed
          * Improved code quality
          * Better testing coverage
          * Enhanced debugging capabilities

          ## Getting Started

          To begin with AI-enhanced development:

          ```ruby
          class AIAssistant
            def generate_code(prompt)
              # AI magic happens here
              ai_service.complete(prompt)
            end
          end
          ```

          This approach has helped our clients achieve remarkable results.
        CONTENT
      end
    end
    
    trait :technical_category do
      category { 'technical-deep-dives' }
      title { 'Scaling Rails Applications to Handle Millions of Users' }
      content do
        <<~CONTENT
          # Scaling Rails for High Traffic

          When your Rails application needs to handle millions of users, performance becomes critical.

          ## Database Optimization

          * Proper indexing strategies
          * Query optimization
          * Connection pooling
          * Read replicas

          ## Caching Strategies

          * Redis for session storage
          * Fragment caching
          * Russian doll caching
          * CDN integration

          ```ruby
          class PostsController < ApplicationController
            caches_action :index, cache_path: proc { |c| 
              "posts-#{c.params[:page]}-#{Post.maximum(:updated_at)}" 
            }
          end
          ```
        CONTENT
      end
    end
    
    trait :case_study_category do
      category { 'client-success-stories' }
      title { 'How We Helped TechCorp Scale Their Platform 10x' }
      content do
        <<~CONTENT
          # TechCorp Success Story

          TechCorp came to us with a scaling challenge that was threatening their business growth.

          ## The Challenge

          * 500% user growth in 6 months
          * Database performance bottlenecks
          * Increasing page load times
          * Customer satisfaction declining

          ## Our Solution

          We implemented a comprehensive performance optimization strategy:

          1. Database query optimization
          2. Caching layer implementation
          3. Infrastructure scaling
          4. Code optimization

          ## Results

          * **90% reduction** in page load times
          * **10x increase** in concurrent users
          * **99.9% uptime** achieved
          * **$2M+ in additional revenue** in first year

          The client was thrilled with the results and has since engaged us for additional projects.
        CONTENT
      end
    end
    
    trait :with_code_examples do
      content do
        <<~CONTENT
          # Code Examples and Best Practices

          Here are some practical examples of our development approach.

          ## Ruby Example

          ```ruby
          class APIController < ApplicationController
            include RateLimited
            
            before_action :authenticate_user!
            
            def create
              @resource = current_user.resources.build(resource_params)
              
              if @resource.save
                render json: @resource, status: :created
              else
                render json: { errors: @resource.errors }, status: :unprocessable_entity
              end
            end
            
            private
            
            def resource_params
              params.require(:resource).permit(:name, :description, :category)
            end
          end
          ```

          ## JavaScript Example

          ```javascript
          class APIClient {
            constructor(baseURL) {
              this.baseURL = baseURL;
              this.headers = {
                'Content-Type': 'application/json'
              };
            }
            
            async post(endpoint, data) {
              try {
                const response = await fetch(`${this.baseURL}${endpoint}`, {
                  method: 'POST',
                  headers: this.headers,
                  body: JSON.stringify(data)
                });
                
                if (!response.ok) {
                  throw new Error(`HTTP error! status: ${response.status}`);
                }
                
                return await response.json();
              } catch (error) {
                console.error('API request failed:', error);
                throw error;
              }
            }
          }
          ```

          These patterns help ensure robust, maintainable code.
        CONTENT
      end
    end
  end
end