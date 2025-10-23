class IssuebadgeSettingsController < ApplicationController
  unloadable
  layout 'admin'
  before_action :require_admin

  def index
    @settings = Setting.plugin_redmine_issuebadge
  end

  def update
    settings = params[:settings] ? params[:settings].permit(:api_key, :api_url) : {}

    Setting.plugin_redmine_issuebadge = Setting.plugin_redmine_issuebadge.merge(settings)

    flash[:notice] = l(:notice_successful_update)
    redirect_to issuebadge_settings_path
  rescue => e
    flash[:error] = e.message
    redirect_to issuebadge_settings_path
  end

  def test_connection
    api_key = params[:api_key]

    result = IssuebadgeIssue.test_connection(api_key)

    render json: result
  rescue => e
    render json: { success: false, message: e.message }
  end
end
