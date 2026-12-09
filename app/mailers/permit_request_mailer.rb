class PermitRequestMailer < ApplicationMailer
  def decision(permit_request)
    @permit_request = permit_request
    mail subject: "Your parking permit request for #{permit_request.plate} was #{permit_request.status}",
         to: permit_request.user.email_address
  end
end
