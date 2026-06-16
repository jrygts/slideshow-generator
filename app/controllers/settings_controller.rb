# frozen_string_literal: true

class SettingsController < ApplicationController
  def show
    @user = current_user
    @user.reset_generation_quota_if_needed!
  end

  def update
    @user = current_user

    if @user.update(settings_params)
      redirect_to settings_path, notice: "Settings updated."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def settings_params
    permitted = params.require(:user).permit(:openrouter_api_key)
    key = permitted[:openrouter_api_key].to_s
    permitted.delete(:openrouter_api_key) if key.blank? || key.include?("•")
    permitted
  end
end