class Admin::PermitRequestsController < Admin::BaseController
  before_action :set_pending_request, only: %i[ approve reject ]

  # Shows pending requests unless the admin filters by another status, a submission date or a plate.
  def index
    @status = params.fetch(:status, "pending")
    @date = Date.iso8601(params[:date].to_s) rescue nil
    @plate = params[:plate].to_s.squish.upcase

    @permit_requests = PermitRequest.includes(:user, :lot).order(:created_at)
    @permit_requests = @permit_requests.where(status: @status) if PermitRequest.statuses.key?(@status)
    @permit_requests = @permit_requests.where(created_at: @date.all_day) if @date
    @permit_requests = @permit_requests.where("plate LIKE ?", "%#{PermitRequest.sanitize_sql_like(@plate)}%") if @plate.present?
  end

  def approve
    @permit_request.approve
    PermitRequestMailer.decision(@permit_request).deliver_later
    redirect_to admin_permit_requests_path, notice: "Approved the request for #{@permit_request.plate}."
  end

  def reject
    if @permit_request.reject(params[:rejection_reason])
      PermitRequestMailer.decision(@permit_request).deliver_later
      redirect_to admin_permit_requests_path, notice: "Rejected the request for #{@permit_request.plate}."
    else
      redirect_to admin_permit_requests_path, alert: "Write a reason to reject the request for #{@permit_request.plate}."
    end
  end

  private
    # Only pending requests can be decided, so a decision can't be changed by replaying the form.
    def set_pending_request
      @permit_request = PermitRequest.pending.find(params[:id])
    end
end
