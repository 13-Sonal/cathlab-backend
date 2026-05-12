class ApplicationController < ActionController::API
  include Authenticable

  rescue_from ActiveRecord::RecordNotFound, with: :not_found_response
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity_response
  rescue_from ActionController::ParameterMissing, with: :bad_request_response

  private

  def not_found_response(exception)
    render json: {
      error_code: 'NOT_FOUND',
      message: exception.message
    }, status: :not_found
  end

  def unprocessable_entity_response(exception)
    render json: {
      error_code: 'VALIDATION_ERROR',
      message: exception.message,
      details: exception.record&.errors&.full_messages
    }, status: :unprocessable_entity
  end

  def bad_request_response(exception)
    render json: {
      error_code: 'INVALID_INPUT',
      message: exception.message
    }, status: :bad_request
  end
end
