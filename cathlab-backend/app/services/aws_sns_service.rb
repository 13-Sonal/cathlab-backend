class AwsSnsService
  def initialize
    @sns_client = Aws::SNS::Client.new(
      region: ENV.fetch('AWS_SNS_REGION', 'us-east-1'),
      access_key_id: ENV.fetch('AWS_ACCESS_KEY_ID'),
      secret_access_key: ENV.fetch('AWS_SECRET_ACCESS_KEY')
    )
  end

  # Send OTP via SMS
  def send_otp(phone_number, otp_code)
    formatted_phone = format_phone_number(phone_number)
    message = build_otp_message(otp_code)
    
    send_sms(formatted_phone, message)
  end

  # Send access link notification
  def send_access_link(phone_number, access_url)
    formatted_phone = format_phone_number(phone_number)
    message = "Your CathLab video is ready. Access it here: #{access_url}"
    
    send_sms(formatted_phone, message)
  end

  private

  def send_sms(phone_number, message)
    @sns_client.publish(
      phone_number: phone_number,
      message: message,
      message_attributes: {
        'AWS.SNS.SMS.SMSType' => {
          data_type: 'String',
          string_value: 'Transactional'
        }
      }
    )
    Rails.logger.info("SMS sent to #{phone_number}")
    true
  rescue Aws::SNS::Errors::ServiceError => e
    Rails.logger.error("SNS SMS sending failed: #{e.message}")
    false
  end

  def format_phone_number(phone)
    # Ensure phone number is in E.164 format (+91xxxxxxxxxx for India)
    cleaned = phone.to_s.gsub(/\D/, '')
    cleaned.start_with?('91') ? "+#{cleaned}" : "+91#{cleaned}"
  end

  def build_otp_message(otp_code)
    validity = ENV.fetch('OTP_VALIDITY_MINUTES', 5)
    "Your CathLab video access OTP is: #{otp_code}. Valid for #{validity} minutes. Do not share this code."
  end
end
