Clearance.configure do |config|
  config.mailer_sender = "reply@example.com"
  config.rotate_csrf_on_sign_in = true
  # ported from community_bookshelf config/initializers/clearance.rb (community_bookshelf#249): match the
  # session cookie (session_store.rb), Secure wherever SSL is enforced and an explicit Lax SameSite.
  config.secure_cookie = Rails.application.config.force_ssl
  config.same_site = :lax
end
