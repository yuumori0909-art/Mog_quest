module Admin::Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_admin_authentication

    helper_method :current_admin, :authenticated_admin?
  end

    class_methods do

    def allow_unauthenticated_access(**options)
      skip_before_action :require_admin_authentication, **options
    end
  end

  private

  def require_admin_authentication
    unless authenticated_admin?
      redirect_to new_admin_session_path
    end
  end

  def current_admin
    return Current.admin if Current.admin.present? && Current.user.nil?

    Current.session = find_admin_session_by_cookie
    Current.admin
  end

  def authenticated_admin?
    current_admin.present?
  end

  def find_admin_session_by_cookie
    session_id = cookies.signed[:admin_session_id]

    if session_id
      Session.where(user_id: nil)
             .where.not(admin_id: nil)
             .find_by(id: session_id)
    end
  end

  def start_new_session_for(admin)
    login_record = admin.sessions.create!(
      user_agent: request.user_agent,
      ip_address: request.remote_ip
    )

    Current.session = login_record

    cookies.signed.permanent[:admin_session_id] = {
      value: login_record.id,
      httponly: true,
      same_site: :lax
    }
  end

  def terminate_session
    if current_admin
      Current.session.destroy
    end

    Current.session = nil
    cookies.delete(:admin_session_id)
  end
end