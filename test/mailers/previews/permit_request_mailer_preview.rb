# Preview all emails at http://localhost:3000/rails/mailers/permit_request_mailer
class PermitRequestMailerPreview < ActionMailer::Preview
  def decision
    PermitRequestMailer.decision(PermitRequest.where.not(status: :pending).take || PermitRequest.take)
  end
end
