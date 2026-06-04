class UsersRegistrationService
  def self.call(user_params)
    User.transaction do
      user = User.new(
        name: user_params[:name],
        email: user_params[:email],
        token: SecureRandom.uuid,
        password_digest: Digest::SHA256.hexdigest(password))

      if user.save
        user.todo_lists.create!(title: 'Default', default: true)
        UserMailer.with(user: self).welcome.deliver_later
        return { success: true, user: user }
      else
        return { success: false, user: user }
      end
    rescue ActiveRecord::RecordInvalid => e
      e.full_messages
    end
  end
  private

  def password(user_params)
    return 'Password can not be blank' if user_params[:password].blank?
    user_params[:password].to_s.strip
  end

end