class IssuebadgeIssuesController < ApplicationController
  unloadable
  layout 'admin'
  before_action :require_login

  def index
    @issues = IssuebadgeIssue.recent.page(params[:page]).per(25)
  end

  def new
    @issue = IssuebadgeIssue.new
    @badges = fetch_badges
  end

  def create
    @issue = IssuebadgeIssue.issue_badge(
      badge_id: params[:issuebadge_issue][:badge_id],
      badge_name: params[:issuebadge_issue][:badge_name],
      recipient_name: params[:issuebadge_issue][:recipient_name],
      recipient_email: params[:issuebadge_issue][:recipient_email],
      user_id: User.current.id
    )

    flash[:notice] = l(:notice_badge_issued_successfully)
    redirect_to issuebadge_issue_path(@issue)
  rescue => e
    flash.now[:error] = e.message
    @badges = fetch_badges
    render :new
  end

  def show
    @issue = IssuebadgeIssue.find(params[:id])
  end

  def destroy
    @issue = IssuebadgeIssue.find(params[:id])
    @issue.destroy
    flash[:notice] = l(:notice_successful_delete)
    redirect_to issuebadge_issues_path
  rescue => e
    flash[:error] = e.message
    redirect_to issuebadge_issues_path
  end

  def certificate
    @issue = IssuebadgeIssue.find(params[:id])
    redirect_to @issue.public_url, allow_other_host: true
  end

  private

  def fetch_badges
    IssuebadgeIssue.sync_badges
  rescue => e
    flash.now[:warning] = e.message
    []
  end
end
