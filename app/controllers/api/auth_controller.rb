module Api
  class AuthController < BaseController
    skip_before_action :set_current_user, only: [:login, :register]

    def login
      user = User.find_by(email: params[:email])
      if user&.valid_password?(params[:password])
        token = generate_jwt(user)
        render json: {
          message: 'Login exitoso',
          token: token,
          user: user_json(user)
        }, status: :ok
      else
        render json: { error: 'Email o contraseña inválidos' }, status: :unauthorized
      end
    end

    def register
      user = User.new(user_params)
      if user.save
        token = generate_jwt(user)
        render json: {
          message: 'Registro exitoso',
          token: token,
          user: user_json(user)
        }, status: :created
      else
        render_errors(user)
      end
    end

    private

    def user_params
      params.require(:user).permit(:email, :password, :password_confirmation)
    end

    def user_json(user)
      {
        id: user.id,
        email: user.email,
        role: user.role
      }
    end
  end
end
