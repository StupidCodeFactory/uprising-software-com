class Admin::ImagesController < Admin::BaseController
  def create
    image_file = params[:image]
    
    if image_file.present? && valid_image?(image_file)
      begin
        # For now, we'll store the image using Active Storage or a simple approach
        # In production, you'd want to use cloud storage like AWS S3
        
        # Simple file upload to public/uploads (not recommended for production)
        uploads_dir = Rails.root.join('public', 'uploads', 'images')
        FileUtils.mkdir_p(uploads_dir) unless Dir.exist?(uploads_dir)
        
        # Generate unique filename
        filename = "#{SecureRandom.uuid}_#{image_file.original_filename}"
        filepath = uploads_dir.join(filename)
        
        # Save the file
        File.open(filepath, 'wb') do |file|
          file.write(image_file.read)
        end
        
        # Return the URL
        image_url = "/uploads/images/#{filename}"
        
        render json: { 
          url: image_url, 
          filename: filename,
          original_filename: image_file.original_filename,
          size: image_file.size,
          status: 'success' 
        }
      rescue StandardError => e
        render json: { 
          error: 'Upload failed', 
          message: e.message,
          status: 'error' 
        }, status: :unprocessable_entity
      end
    else
      render json: { 
        error: 'Invalid image file', 
        status: 'error' 
      }, status: :unprocessable_entity
    end
  end

  private

  def valid_image?(file)
    return false unless file.respond_to?(:content_type)
    
    allowed_types = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif', 'image/webp']
    allowed_types.include?(file.content_type) && file.size <= 5.megabytes
  end
end