class ServicesController < ApplicationController
  include MetaTaggable
  
  before_action :store_utm_params

  def index
    @services = [
      {
        slug: 'ai-accelerated-development',
        title: 'AI-Accelerated Development',
        description: 'Leverage AI to build production-ready applications 3x faster'
      },
      {
        slug: 'rapid-prototyping',
        title: 'Rapid Prototyping',
        description: 'From idea to working prototype in days, not weeks'
      },
      {
        slug: 'technical-architecture',
        title: 'Technical Architecture',
        description: 'Scalable, maintainable architectures for growing companies'
      },
      {
        slug: 'code-modernization',
        title: 'Code Modernization',
        description: 'Transform legacy systems into modern, efficient applications'
      },
      {
        slug: 'technical-advisory',
        title: 'Technical Advisory',
        description: 'Strategic technical guidance for CTOs and engineering leaders'
      },
      {
        slug: 'performance-optimization',
        title: 'Performance Optimization',
        description: 'Make your applications faster, more scalable, and cost-effective'
      }
    ]
    
    set_meta_tags_for_page(
      title: 'Professional Software Development Services',
      description: 'Comprehensive AI-enhanced software development services. From rapid prototyping to enterprise architecture, we accelerate your development with cutting-edge practices.',
      keywords: [
        'AI software development',
        'Rails consulting services',
        'technical architecture',
        'MVP development',
        'code modernization',
        'performance optimization',
        'rapid prototyping',
        'technical advisory'
      ]
    )
    
    set_structured_data(:organization)
    
    # Set breadcrumbs
    breadcrumbs = [
      { name: 'Home', url: root_url },
      { name: 'Services', url: services_url }
    ]
    set_structured_data(:breadcrumbs, breadcrumbs)
  end

  def show
    @service_slug = params[:id]
    @service = find_service(@service_slug)
    
    unless @service
      redirect_to services_path, alert: 'Service not found'
      return
    end
    
    set_meta_tags_for_service(@service)
    set_structured_data(:service, @service)
    
    # Set breadcrumbs for individual service
    breadcrumbs = [
      { name: 'Home', url: root_url },
      { name: 'Services', url: services_url },
      { name: @service[:title], url: service_url(@service[:slug]) }
    ]
    set_structured_data(:breadcrumbs, breadcrumbs)
  end

  private

  def find_service(slug)
    services = [
      {
        slug: 'ai-accelerated-development',
        title: 'AI-Accelerated Development',
        description: 'Leverage AI to build production-ready applications 3x faster',
        features: ['AI-powered code generation', 'Automated testing', 'Smart refactoring', 'Intelligent debugging']
      },
      {
        slug: 'rapid-prototyping',
        title: 'Rapid Prototyping',
        description: 'From idea to working prototype in days, not weeks',
        features: ['MVP development', 'User testing', 'Iterative design', 'Market validation']
      },
      {
        slug: 'technical-architecture',
        title: 'Technical Architecture',
        description: 'Scalable, maintainable architectures for growing companies',
        features: ['System design', 'Database architecture', 'API design', 'Microservices']
      },
      {
        slug: 'code-modernization',
        title: 'Code Modernization',
        description: 'Transform legacy systems into modern, efficient applications',
        features: ['Legacy migration', 'Performance improvement', 'Security updates', 'Modern frameworks']
      },
      {
        slug: 'technical-advisory',
        title: 'Technical Advisory',
        description: 'Strategic technical guidance for CTOs and engineering leaders',
        features: ['Technology strategy', 'Team scaling', 'Process optimization', 'Risk assessment']
      },
      {
        slug: 'performance-optimization',
        title: 'Performance Optimization',
        description: 'Make your applications faster, more scalable, and cost-effective',
        features: ['Database optimization', 'Caching strategies', 'Load testing', 'Cost reduction']
      }
    ]
    
    services.find { |service| service[:slug] == slug }
  end
end