class Admin::InquiriesController < Admin::BaseController
  before_action :find_inquiry, only: [:show, :update, :destroy]

  def index
    @inquiries = Inquiry.includes(:inquiry)
    @inquiries = @inquiries.by_status(params[:status]) if params[:status].present?
    @inquiries = @inquiries.recent.page(params[:page])
    
    @status_counts = {
      all: Inquiry.count,
      new: Inquiry.new_inquiries.count,
      qualified: Inquiry.qualified.count
    }
  end

  def show
  end

  def update
    if @inquiry.update(inquiry_update_params)
      respond_to do |format|
        format.html { redirect_to admin_inquiry_path(@inquiry), notice: 'Inquiry updated successfully.' }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace(
            "inquiry_#{@inquiry.id}_status",
            partial: 'admin/inquiries/status',
            locals: { inquiry: @inquiry }
          )
        }
      end
    else
      respond_to do |format|
        format.html { render :show, status: :unprocessable_entity }
        format.turbo_stream { head :unprocessable_entity }
      end
    end
  end

  def destroy
    @inquiry.destroy
    redirect_to admin_inquiries_path, notice: 'Inquiry deleted successfully.'
  end

  private

  def find_inquiry
    @inquiry = Inquiry.find(params[:id])
  end

  def inquiry_update_params
    params.require(:inquiry).permit(:status)
  end
end