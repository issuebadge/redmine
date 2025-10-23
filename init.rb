Redmine::Plugin.register :redmine_issuebadge do
  name 'IssueBadge Certificate Generator'
  author 'IssueBadge Team'
  description 'Issue beautiful digital certificates and badges using IssueBadge API'
  version '1.0.0'
  url 'https://issuebadge.com'
  author_url 'https://issuebadge.com'

  settings default: {
    'api_key' => '',
    'api_url' => 'https://app.issuebadge.com/api/v1'
  }, partial: 'settings/issuebadge_settings'

  menu :admin_menu, :issuebadge,
       { controller: 'issuebadge_settings', action: 'index' },
       caption: 'IssueBadge',
       html: { class: 'icon icon-certificate' }

  menu :admin_menu, :issuebadge_badges,
       { controller: 'issuebadge_badges', action: 'index' },
       caption: 'Badge Templates',
       parent: :issuebadge

  menu :admin_menu, :issuebadge_issues,
       { controller: 'issuebadge_issues', action: 'index' },
       caption: 'Issued Badges',
       parent: :issuebadge

  permission :view_issuebadge, {
    issuebadge_settings: [:index],
    issuebadge_badges: [:index],
    issuebadge_issues: [:index, :new, :create]
  }, require: :loggedin

  permission :manage_issuebadge, {
    issuebadge_settings: [:index, :update],
    issuebadge_badges: [:index, :sync],
    issuebadge_issues: [:index, :new, :create, :destroy]
  }, require: :member
end
