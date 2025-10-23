class CreateIssuebadgeIssues < ActiveRecord::Migration[5.2]
  def change
    create_table :issuebadge_issues do |t|
      t.string :badge_id, null: false
      t.string :badge_name, null: false
      t.string :recipient_name, null: false
      t.string :recipient_email
      t.string :issue_id, null: false
      t.text :public_url
      t.references :user, foreign_key: true

      t.timestamps
    end

    add_index :issuebadge_issues, :badge_id
    add_index :issuebadge_issues, :issue_id, unique: true
    add_index :issuebadge_issues, :created_at
  end
end
