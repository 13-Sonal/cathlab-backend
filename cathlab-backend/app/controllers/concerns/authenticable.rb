module Authenticable
  extend ActiveSupport::Concern

  included do
    before_action :authorize_request
    attr_reader :current_user, :current_hospital
  end

  private

  def authorize_request
    header = request.headers['Authorization']
    token = header.split(' ').last if header

    unless token
      render_unauthorized('Missing authorization token')
      return
    end

    auth_data = JwtService.verify_token(token)
    
    unless auth_data
      render_unauthorized('Invalid or expired token')
      return
    end

    @current_user = auth_data[:user]
    @current_hospital_id = request.headers['X-Hospital-Id'] || auth_data[:hospital_id]

    # Verify user has access to the hospital
    if @current_hospital_id && !@current_user.has_access_to_hospital?(@current_hospital_id)
      render_forbidden('Access denied to this hospital')
      return
    end

    @current_hospital = Hospital.find_by(id: @current_hospital_id) if @current_hospital_id
  end

  def require_administrator
    unless @current_user&.administrator?
      render_forbidden('Administrator access required')
    end
  end

  def require_hospital_context
    unless @current_hospital
      render_error('Hospital context required', :bad_request, 'HOSPITAL_REQUIRED')
    end
  end

  def render_unauthorized(message = 'Unauthorized')
    render_error(message, :unauthorized, 'UNAUTHORIZED')
  end

  def render_forbidden(message = 'Forbidden')
    render_error(message, :forbidden, 'FORBIDDEN')
  end

  def render_error(message, status = :bad_request, error_code = 'ERROR')
    render json: {
      error_code: error_code,
      message: message
    }, status: status
  end

  def render_success(data, message: nil, status: :ok)
    response = data
    response[:message] = message if message
    render json: response, status: status
  end
end
