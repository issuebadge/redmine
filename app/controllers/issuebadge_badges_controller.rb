class IssuebadgeBadgesController < ApplicationController
  unloadable
  layout 'admin'
  before_action :require_login

  def index
    begin
      @badges = IssuebadgeIssue.sync_badges
    rescue => e
      flash.now[:error] = e.message
      @badges = []
    end
  end

  def sync
    begin
      @badges = IssuebadgeIssue.sync_badges
      flash[:notice] = l(:notice_badges_synced)
      redirect_to issuebadge_badges_path
    rescue => e
      flash[:error] = e.message
      redirect_to issuebadge_badges_path
    end
  end
end
