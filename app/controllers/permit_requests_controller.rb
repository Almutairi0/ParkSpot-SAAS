class PermitRequestsController < ApplicationController
  before_action :require_student_or_staff

  def index
    @permit_requests = Current.user.permit_requests.includes(:lot).order(created_at: :desc)
  end

  def new
    @permit_request = PermitRequest.new(starts_on: Date.current)
  end

  def create
    @permit_request = Current.user.permit_requests.build(permit_request_params)

    if @permit_request.save
      redirect_to permit_requests_path, notice: "Permit request for #{@permit_request.plate} submitted. Its status is Pending."
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def permit_request_params
      params.expect(permit_request: [ :plate, :vehicle_type, :lot_id, :starts_on, :ends_on ])
    end

    def require_student_or_staff
      redirect_to root_path, alert: "Permit requests are for students and staff." if Current.user.admin?
    end
end
