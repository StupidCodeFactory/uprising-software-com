Product Requirements Document: Uprising Software Website
1. Executive Summary
Uprising Software is a boutique software consultancy leveraging AI-augmented development practices to deliver enterprise-grade solutions with exceptional speed and quality. This PRD outlines the development of a lead-generation focused website that positions the company as a premium technical partner for ambitious companies.
2. Project Overview
2.1 Business Objectives
* Generate 10-15 qualified leads per month through organic and paid channels
* Establish thought leadership in AI-enhanced software development
* Convert 15% of leads to initial consultations
* Achieve $500K+ in annual contract value within first year
2.2 Success Criteria
* 2,000+ organic visitors/month within 6 months
* 2%+ conversion rate on contact forms
* <2s page load time
* 90+ Lighthouse scores across all metrics
3. User Stories
3.1 Visitor Stories
As a CTO of a growing startup
I want to quickly understand how AI-enhanced development can accelerate my product roadmap
So that I can evaluate if this consultancy fits my needs

As an enterprise technical lead
I want to see proven experience with large-scale systems
So that I can trust this consultancy with critical projects

As a founder needing an MVP
I want to understand the development process and timeline
So that I can make an informed decision quickly
3.2 Admin Stories
As an admin
I want to manage blog content with a rich text editor
So that I can publish high-quality content efficiently

As an admin
I want to track and respond to inquiries
So that I can convert leads effectively
4. Information Architecture
4.1 Sitemap
/
├── /services
│   ├── /services/ai-accelerated-development
│   ├── /services/rapid-prototyping
│   ├── /services/technical-architecture
│   ├── /services/code-modernization
│   ├── /services/technical-advisory
│   └── /services/performance-optimization
├── /approach
├── /case-studies
│   ├── /case-studies/deliveroo-scaling
│   ├── /case-studies/bp-code-review
│   └── /case-studies/uk-government-transformation
├── /insights
│   ├── /insights/[blog-slug]
│   └── /insights/category/[category-slug]
├── /contact
├── /privacy-policy
├── /terms
└── /admin (hidden)
    ├── /admin/dashboard
    ├── /admin/inquiries
    ├── /admin/blog-posts
    └── /admin/settings
5. Technical Specifications
5.1 Required Gems
Core Framework:
* rails (~> 8.0) - Main framework
* pg - PostgreSQL adapter
* redis - Caching and background jobs
* puma - Web server
Authentication & Security:
* devise - Authentication framework
* omniauth-google-oauth2 - Google OAuth integration
* recaptcha - Spam protection
* rack-attack - Rate limiting
Frontend & Assets:
* haml-rails - HAML templating
* tailwindcss-rails - CSS framework
* turbo-rails - Hotwire for dynamic updates
* stimulus-rails - JavaScript framework
* image_processing - Image optimization
* propshaft - Asset pipeline
Content Management:
* Lexxy Editor (https://github.com/basecamp/lexxy) - Rich text editor for blog posts
    * Note: NOT using Trix editor
    * Implement Lexxy for markdown-like editing with preview
* redcarpet - Markdown processing for content rendering
* rouge - Syntax highlighting for code blocks
SEO & Performance:
* friendly_id - SEO-friendly URLs
* sitemap_generator - XML sitemap generation
* meta-tags - SEO meta tag management
Testing (Test Group):
* rspec-rails - Testing framework
* capybara - Integration testing
* selenium-webdriver - Browser automation
* factory_bot_rails - Test data generation
Development Tools (Development Group):
* letter_opener - Email preview in development
* bullet - N+1 query detection
* annotate - Schema documentation
5.2 Database Schema
# Schema Design

create_table :inquiries do |t|
  t.string :name, null: false
  t.string :company
  t.string :email, null: false
  t.string :phone
  t.string :project_type
  t.string :budget_range
  t.text :message
  t.string :status, default: 'new'
  t.json :utm_params
  t.string :ip_address
  t.timestamps
end

create_table :blog_posts do |t|
  t.string :title, null: false
  t.string :slug, null: false, index: { unique: true }
  t.text :content # Lexxy editor content
  t.text :excerpt
  t.string :featured_image
  t.string :category
  t.json :seo_metadata
  t.string :status, default: 'draft'
  t.datetime :published_at
  t.integer :views_count, default: 0
  t.timestamps
end

create_table :newsletter_subscribers do |t|
  t.string :email, null: false, index: { unique: true }
  t.string :status, default: 'active'
  t.json :utm_params
  t.timestamps
end

create_table :users do |t|
  t.string :email, null: false
  t.string :provider
  t.string :uid
  t.string :name
  t.timestamps
end
5.3 Key Implementation Details
Blog Editor Configuration:
* Integrate Lexxy editor for admin blog post creation
* Custom toolbar configuration for developer-focused content
* Live preview using Turbo Frames
* Auto-save functionality every 30 seconds
* Support for code blocks with syntax highlighting
* Image upload with drag-and-drop support
Tailwind CSS Structure:
/* Using BEM methodology via Tailwind layers */
@layer components {
  .btn-primary { @apply ... }
  .card { @apply ... }
  .form-input { @apply ... }
}

@layer utilities {
  .text-gradient { @apply ... }
  .hover-lift { @apply ... }
}
6. Acceptance Criteria
6.1 Homepage
* [ ] Hero section loads in <1s
* [ ] Client logos animate on scroll
* [ ] Service cards have hover states
* [ ] Blog posts load via Turbo
* [ ] CTA buttons track conversions
6.2 Contact Form
* [ ] Validates all required fields
* [ ] Shows loading state during submission
* [ ] Sends email notification to admin
* [ ] Stores UTM parameters
* [ ] Rate limits to 5 submissions/hour per IP
6.3 Blog System
* [ ] Lexxy editor integrated and functional
* [ ] Live preview updates in <100ms
* [ ] SEO metadata fields present
* [ ] Social sharing buttons work
* [ ] Related posts algorithm functioning
6.4 Admin Panel
* [ ] Google OAuth login working
* [ ] No public access possible
* [ ] Inquiry status updates persist
* [ ] Blog drafts auto-save
* [ ] Responsive on mobile devices
7. Go-to-Market Timeline
Phase 1: Foundation (Weeks 1-2)
* Set up Rails application with required gems
* Implement basic routing and controllers
* Create database schema
* Set up CI/CD pipeline
Phase 2: Core Features (Weeks 3-4)
* Build homepage with all sections
* Implement contact form with validations
* Create service pages
* Set up admin authentication
Phase 3: Content Management (Weeks 5-6)
* Integrate Lexxy editor for blog system
* Create admin dashboard
* Implement inquiry management
* Add SEO optimizations
Phase 4: Polish & Optimization (Week 7)
* Performance optimization
* Responsive design refinements
* Security audit
* Cross-browser testing
Phase 5: Launch Preparation (Week 8)
* Content creation (initial blog posts)
* Google Analytics setup
* XML sitemap generation
* Production deployment
Phase 6: Post-Launch (Ongoing)
* A/B testing implementation
* Content calendar execution
* PPC campaign launch
* Performance monitoring
8. Risk Mitigation
Risk	Mitigation Strategy
Low organic traffic	Invest in content marketing pre-launch
Poor conversion rates	Implement A/B testing from day 1
Technical debt	Maintain 80%+ test coverage
Security vulnerabilities	Regular dependency updates, security headers
Scaling issues	Design for horizontal scaling from start
9. Monitoring & Analytics
9.1 Key Metrics
* Organic traffic growth rate
* Conversion funnel performance
* Average session duration
* Inquiry quality score
* Blog engagement rate
9.2 Tools
* Google Analytics 4
* Google Search Console
* Sentry for error tracking
* Skylight for performance monitoring
* Hotjar for user behavior analysis
This PRD provides a complete roadmap for building a high-converting, technically sophisticated website that positions Uprising Software as a premium AI-enhanced consultancy while maintaining the flexibility to scale operations in the future.
