# frozen_string_literal: true

class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  stale_when_importmap_changes

  before_action :authenticate_user!

  helper_method :current_user_quota_remaining

  def after_sign_in_path_for(_resource)
    slideshows_path
  end

  def after_sign_up_path_for(_resource)
    slideshows_path
  end

  private

  def current_user_quota_remaining
    return nil unless current_user

    current_user.generations_remaining
  end
end