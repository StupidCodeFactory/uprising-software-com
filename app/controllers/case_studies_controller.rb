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
    @case_study = find_case_study(@case_study_slug)
    
    unless @case_study
      redirect_to case_studies_path, alert: 'Case study not found'
      return
    end
    
    set_meta_tags_for_case_study(@case_study)
    
    # Set breadcrumbs for individual case study
    breadcrumbs = [
      { name: 'Home', url: root_url },
      { name: 'Case Studies', url: case_studies_url },
      { name: @case_study[:title], url: case_study_url(@case_study[:slug]) }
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
        challenge: 'Handle 10x traffic growth during peak hours without system failures',
        solution: 'Implemented microservices architecture with Redis caching and auto-scaling',
        results: '99.9% uptime during peak demand, 50% faster order processing',
        technologies: ['Ruby on Rails', 'Redis', 'PostgreSQL', 'Docker', 'Kubernetes'],
        timeline: '3 months',
        team_size: '4 engineers'
      },
      {
        slug: 'bp-code-review',
        title: 'BP Energy Trading Platform Review',
        company: 'BP',
        industry: 'Energy',
        challenge: 'Legacy trading system needed security audit and performance optimization',
        solution: 'Comprehensive code review, security hardening, and performance optimization',
        results: '40% performance improvement, zero security vulnerabilities found',
        technologies: ['Java', 'Spring', 'Oracle', 'Apache Kafka'],
        timeline: '2 months',
        team_size: '3 engineers'
      },
      {
        slug: 'uk-government-transformation',
        title: 'UK Government Digital Transformation',
        company: 'UK Government',
        industry: 'Government',
        challenge: 'Modernize legacy citizen-facing digital services for better accessibility',
        solution: 'Cloud-native architecture rebuild with focus on accessibility and mobile-first design',
        results: '60% faster service delivery, WCAG 2.1 AA compliance achieved',
        technologies: ['Node.js', 'React', 'AWS', 'PostgreSQL'],
        timeline: '6 months',
        team_size: '8 engineers'
      }
    ]
    
    case_studies.find { |case_study| case_study[:slug] == slug }
  end
end