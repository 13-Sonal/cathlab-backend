module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authorize_request, only: [:login]

      # POST /api/v1/auth/login
      def login
        user = User.find_by(username: params[:username])

        if user&.authenticate(params[:password])
          unless user.active?
            return render_error('Account is inactive', :unauthorized, 'ACCOUNT_INACTIVE')
          end

          # Get user's hospitals
          hospitals = user.hospitals.active.map do |hospital|
            {
              id: hospital.id,
              name: hospital.name,
              code: hospital.code
            }
          end

          # Generate token with first hospital as default
          default_hospital_id = hospitals.first&.dig(:id)
          token = JwtService.generate_token_for_user(user, default_hospital_id)

          render_success({
            token: token,
            user: {
              id: user.id,
              name: user.name,
              username: user.username,
              role: user.role,
              email: user.email
            },
            hospitals: hospitals
          })
        else
          render_error('Invalid username or password', :unauthorized, 'INVALID_CREDENTIALS')
        end
      end

      # POST /api/v1/auth/switch-hospital
      def switch_hospital
        hospital_id = params[:hospital_id]
        
        unless current_user.has_access_to_hospital?(hospital_id)
          return render_forbidden('Access denied to this hospital')
        end

        hospital = Hospital.find_by(id: hospital_id)
        unless hospital
          return render_error('Hospital not found', :not_found, 'HOSPITAL_NOT_FOUND')
        end

        # Generate new token with updated hospital context
        token = JwtService.generate_token_for_user(current_user, hospital_id)

        render_success({
          message: 'Hospital switched successfully',
          token: token,
          hospital: {
            id: hospital.id,
            name: hospital.name,
            code: hospital.code
          }
        })
      end
    end
  end
end
