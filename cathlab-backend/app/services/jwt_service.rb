class JwtService
  SECRET_KEY = ENV.fetch('JWT_SECRET_KEY', Rails.application.credentials.secret_key_base)
  EXPIRATION_HOURS = ENV.fetch('JWT_EXPIRATION_HOURS', 24).to_i

  def self.encode(payload, exp = EXPIRATION_HOURS.hours.from_now)
    payload[:exp] = exp.to_i
    JWT.encode(payload, SECRET_KEY, 'HS256')
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY, true, { algorithm: 'HS256' })[0]
    HashWithIndifferentAccess.new(decoded)
  rescue JWT::DecodeError, JWT::ExpiredSignature => e
    Rails.logger.error("JWT decode error: #{e.message}")
    nil
  end

  def self.generate_token_for_user(user, hospital_id = nil)
    payload = {
      user_id: user.id,
      username: user.username,
      role: user.role,
      hospital_id: hospital_id
    }
    encode(payload)
  end

  def self.verify_token(token)
    decoded = decode(token)
    return nil unless decoded

    user = User.find_by(id: decoded[:user_id])
    return nil unless user&.active?

    { user: user, hospital_id: decoded[:hospital_id] }
  end
end
