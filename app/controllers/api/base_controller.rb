module Api
  class BaseController < ApplicationController
    skip_before_action :verify_authenticity_token
    before_action :set_current_user

    rescue_from CanCan::AccessDenied do |exception|
      render json: { error: 'No autorizado' }, status: :forbidden
    end

    rescue_from ActiveRecord::RecordNotFound do |exception|
      render json: { error: 'Recurso no encontrado' }, status: :not_found
    end

    private

    def set_current_user
      token = extract_token_from_header
      return if token.blank?

      begin
        secret_key = Rails.application.credentials.secret_key_base || Rails.application.key_generator.secret
        decoded_token = JWT.decode(token, secret_key, true, algorithm: 'HS256')
        @current_user = User.find(decoded_token[0]['user_id'])
      rescue JWT::ExpiredSignature
        render json: { error: 'Token expirado' }, status: :unauthorized
      rescue JWT::DecodeError
        render json: { error: 'Token inválido' }, status: :unauthorized
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Usuario no encontrado' }, status: :unauthorized
      end
    end

    def authenticate_api_user!
      return render json: { error: 'Token no proporcionado' }, status: :unauthorized unless @current_user
    end

    def extract_token_from_header
      return nil unless request.headers['Authorization'].present?

      request.headers['Authorization'].split(' ').last
    end

    def current_user
      @current_user
    end

    def generate_jwt(user)
      payload = {
        user_id: user.id,
        email: user.email,
        role: user.role,
        exp: 24.hours.from_now.to_i
      }
      secret_key = Rails.application.credentials.secret_key_base || Rails.application.key_generator.secret
      JWT.encode(payload, secret_key, 'HS256')
    end

    def render_errors(record)
      render json: { errors: record.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
