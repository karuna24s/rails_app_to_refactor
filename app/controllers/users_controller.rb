# frozen_string_literal: true

class UsersController < ApplicationController
  # Refactor: There is so so many steps in this action. We should keep controllers thin and either create a service object or a helper method to handle the user creation.
  def create
    # Refactor:move the user_params to a private method for strong paramaters validation
    # user_params = user_params
    result = UserRegistrationService.call(user_params)

    if result[:success]
      render_json(201, user: result[:user].as_json(only: [:id, :name, :token]))
    else
      render_json(422, user: result[:user].errors_as_json)
    end
    # # Refactor: move the password and password_confirmation to the user model for validation and even on the database level.
    # # Also use bcrypt gem for password hashing and validation instead of the User controller and model.
    # password = user_params[:password].to_s.strip
    # password_confirmation = user_params[:password_confirmation].to_s.strip
    # # Errors handlings for controller level validation should be handled in the application controller such as show_parameter_missing_error.
    # errors = {}
    # errors[:password] = ["can't be blank"] if password.blank?
    # errors[:password_confirmation] = ["can't be blank"] if password_confirmation.blank?

    # if errors.present?
    #   render_json(422, user: errors)
    # else
    #   if password != password_confirmation
    #     render_json(422, user: { password_confirmation: ["doesn't match password"] })
    #   else
    #     # Refactor: use bcrypt gem for password hashing and validation instead of the Digest::SHA256.hexdigest and move into the user model. if the the user model become too big create a service object to handle the user creation.


    #     user = User.new(
    #       name: user_params[:name],
    #       email: user_params[:email],
    #       token: SecureRandom.uuid,
    #       password_digest: password_digest
    #     )

    #     if user.save
    #       render_json(201, user: user.as_json(only: [:id, :name, :token]))
    #     else
    #       render_json(422, user: user.errors.as_json)
    #     end
    #   end
    # end
  end

  def show
    perform_if_authenticated
  end
# Praise: This is a good example of how to use the perform_if_authenticated helper method to authenticate the user and perform the action if the user is authenticated.
  def destroy
    perform_if_authenticated do
      current_user.destroy
    end
  end

  private

    def perform_if_authenticated(&block)
      authenticate_user do
        block.call if block

        render_json(200, user: { email: current_user.email })
      end
    end

    def user_params
      params.require(:user).permit(:name, :email, :password, :password_confirmation)
    end
end
