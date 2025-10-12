require 'ostruct'

class CaseStudiesController < ApplicationController
  include MetaTaggable
  
  before_action :store_utm_params

  def index
    @case_studies = [
      {
        slug: 'deliveroo-scaling',
        title: 'Scaling Deliveroo\'s Order System',
        company: 'Deliveroo',
        challenge: 'Handle 10x traffic growth during peak hours',
        solution: 'Microservices architecture with intelligent caching',
        results: '99.9% uptime during peak demand',
        industry: 'Food Delivery'
      },
      {
        slug: 'bp-code-review',
        title: 'BP Energy Trading Platform Review',
        company: 'BP',
        challenge: 'Legacy system security and performance audit',
        solution: 'Comprehensive code review and modernization roadmap',
        results: '40% performance improvement, zero security vulnerabilities',
        industry: 'Energy'
      },
      {
        slug: 'uk-government-transformation',
        title: 'UK Government Digital Transformation',
        company: 'UK Government',
        challenge: 'Modernize citizen-facing digital services',
        solution: 'Cloud-native architecture with accessibility focus',
        results: '60% faster citizen service delivery',
        industry: 'Government'
      }
    ]
    
    set_meta_tags_for_page(
      title: 'Client Case Studies | Software Development Success Stories',
      description: 'Explore real-world case studies showcasing our AI-enhanced software development successes with clients like Deliveroo, BP, and UK Government. See measurable results and project outcomes.',
      keywords: [
        'software development case studies',
        'client success stories',
        'Rails consulting results',
        'AI development projects',
        'software engineering case studies',
        'deliveroo case study',
        'bp software development',
        'uk government digital transformation',
        'client testimonials',
        'project outcomes'
      ]
    )
    
    # Set breadcrumbs
    breadcrumbs = [
      { name: 'Home', url: root_url },
      { name: 'Case Studies', url: case_studies_url }
    ]
    set_structured_data(:breadcrumbs, breadcrumbs)
  end

  def show
    @case_study_slug = params[:id]
    case_study_data = find_case_study(@case_study_slug)
    
    unless case_study_data
      redirect_to case_studies_path, alert: 'Case study not found'
      return
    end
    
    # Convert hash to OpenStruct for dot notation access in views
    @case_study = OpenStruct.new(case_study_data)
    
    set_meta_tags_for_case_study(case_study_data)
    
    # Set breadcrumbs for individual case study
    breadcrumbs = [
      { name: 'Home', url: root_url },
      { name: 'Case Studies', url: case_studies_url },
      { name: case_study_data[:title], url: case_study_url(case_study_data[:slug]) }
    ]
    set_structured_data(:breadcrumbs, breadcrumbs)
  end

  private

  def find_case_study(slug)
    case_studies = [
      {
        slug: 'deliveroo-scaling',
        title: 'Scaling Deliveroo\'s Order System',
        company: 'Deliveroo',
        industry: 'Food Delivery',
        excerpt: 'How we optimized Deliveroo\'s order processing system to handle 10M+ daily orders with 40% improved performance.',
        challenge: 'Handle 10x traffic growth during peak hours without system failures',
        solution: 'Implemented microservices architecture with Redis caching and auto-scaling',
        results: '99.9% uptime during peak demand, 50% faster order processing',
        content: '<h2>The Challenge</h2><p>Deliveroo was experiencing rapid growth and needed their order processing system to handle 10x more traffic during peak hours without failures.</p><h2>Our Solution</h2><p>We implemented a microservices architecture with intelligent Redis caching and auto-scaling capabilities.</p><h2>Results</h2><p>Achieved 99.9% uptime during peak demand with 50% faster order processing, enabling Deliveroo to scale to 10M+ daily orders.</p>',
        technologies: ['Ruby on Rails', 'Redis', 'PostgreSQL', 'Docker', 'Kubernetes'],
        metrics: [
          { value: '40%', label: 'Performance Boost' },
          { value: '60%', label: 'Cost Reduction' },
          { value: '10M+', label: 'Daily Orders' }
        ],
        timeline: '3 months',
        team_size: '4 engineers'
      },
      {
        slug: 'bp-code-review',
        title: 'BP Energy Trading Platform Review',
        company: 'BP',
        industry: 'Energy',
        excerpt: 'Comprehensive code audit and modernization of BP\'s internal systems, reducing technical debt by 60%.',
        challenge: 'Legacy trading system needed security audit and performance optimization',
        solution: 'Comprehensive code review, security hardening, and performance optimization',
        results: '40% performance improvement, zero security vulnerabilities found',
        content: '<h2>The Challenge</h2><p>BP\'s legacy energy trading platform required a comprehensive security audit and performance optimization to meet modern standards.</p><h2>Our Solution</h2><p>We conducted a thorough code review, implemented security hardening measures, and optimized performance bottlenecks.</p><h2>Results</h2><p>Delivered 40% performance improvement with zero security vulnerabilities, ensuring compliance and reliability.</p>',
        technologies: ['Java', 'Spring', 'Oracle', 'Apache Kafka'],
        metrics: [
          { value: '60%', label: 'Debt Reduction' },
          { value: '50%', label: 'Faster Deployments' },
          { value: '100%', label: 'Security Compliance' }
        ],
        timeline: '2 months',
        team_size: '3 engineers'
      },
      {
        slug: 'uk-government-transformation',
        title: 'UK Government Digital Transformation',
        company: 'UK Government',
        industry: 'Government',
        excerpt: 'Modernized legacy government systems to improve citizen services, reduce costs by 50%, and enhance security.',
        challenge: 'Modernize legacy citizen-facing digital services for better accessibility',
        solution: 'Cloud-native architecture rebuild with focus on accessibility and mobile-first design',
        results: '60% faster service delivery, WCAG 2.1 AA compliance achieved',
        content: '<h2>The Challenge</h2><p>The UK Government needed to modernize their legacy citizen-facing digital services to improve accessibility and efficiency.</p><h2>Our Solution</h2><p>We rebuilt the system with cloud-native architecture, focusing on accessibility and mobile-first design principles.</p><h2>Results</h2><p>Achieved 60% faster service delivery with full WCAG 2.1 AA compliance, serving 2M+ citizens more effectively.</p>',
        technologies: ['Node.js', 'React', 'AWS', 'PostgreSQL'],
        metrics: [
          { value: '50%', label: 'Cost Reduction' },
          { value: '80%', label: 'Faster Processing' },
          { value: '2M+', label: 'Citizens Served' }
        ],
        timeline: '6 months',
        team_size: '8 engineers'
      }
    ]
    
    case_studies.find { |case_study| case_study[:slug] == slug }
  end
end