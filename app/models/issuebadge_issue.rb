class IssuebadgeIssue < ActiveRecord::Base
  unloadable

  belongs_to :user

  validates :badge_id, presence: true
  validates :badge_name, presence: true
  validates :recipient_name, presence: true
  validates :issue_id, presence: true, uniqueness: true
  validates :recipient_email, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }

  scope :recent, -> { order(created_at: :desc) }
  scope :by_badge, ->(badge_id) { where(badge_id: badge_id) }

  def self.issue_badge(params)
    api_key = Setting.plugin_redmine_issuebadge['api_key']
    api_url = Setting.plugin_redmine_issuebadge['api_url']

    raise 'API key not configured' if api_key.blank?

    require 'net/http'
    require 'json'
    require 'securerandom'

    uri = URI("#{api_url}/issue/create")

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true if uri.scheme == 'https'

    request = Net::HTTP::Post.new(uri.path, {
      'Content-Type' => 'application/json',
      'Authorization' => "Bearer #{api_key}"
    })

    payload = {
      name: params[:recipient_name],
      badge_id: params[:badge_id],
      idempotency_key: SecureRandom.uuid
    }

    payload[:email] = params[:recipient_email] if params[:recipient_email].present?

    request.body = payload.to_json

    response = http.request(request)
    data = JSON.parse(response.body)

    if response.code.to_i == 200 && data['success']
      create!(
        badge_id: params[:badge_id],
        badge_name: params[:badge_name],
        recipient_name: params[:recipient_name],
        recipient_email: params[:recipient_email],
        issue_id: data['IssueId'],
        public_url: data['publicUrl'],
        user_id: params[:user_id]
      )
    else
      raise data['message'] || 'Failed to issue badge'
    end
  end

  def self.sync_badges
    api_key = Setting.plugin_redmine_issuebadge['api_key']
    api_url = Setting.plugin_redmine_issuebadge['api_url']

    raise 'API key not configured' if api_key.blank?

    require 'net/http'
    require 'json'

    uri = URI("#{api_url}/badge/getall")

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true if uri.scheme == 'https'

    request = Net::HTTP::Get.new(uri.path, {
      'Content-Type' => 'application/json',
      'Authorization' => "Bearer #{api_key}"
    })

    response = http.request(request)
    data = JSON.parse(response.body)

    if response.code.to_i == 200 && data['success']
      data['data'] || []
    else
      raise data['message'] || 'Failed to fetch badges'
    end
  end

  def self.test_connection(api_key)
    api_url = Setting.plugin_redmine_issuebadge['api_url']

    require 'net/http'
    require 'json'

    uri = URI("#{api_url}/validate-key")

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true if uri.scheme == 'https'

    request = Net::HTTP::Post.new(uri.path, {
      'Content-Type' => 'application/json',
      'Authorization' => "Bearer #{api_key}"
    })

    response = http.request(request)
    data = JSON.parse(response.body)

    if response.code.to_i == 200 && data['success']
      { success: true, message: "Connected as: #{data['user']['name']}" }
    else
      { success: false, message: 'Invalid API key' }
    end
  rescue => e
    { success: false, message: e.message }
  end
end
