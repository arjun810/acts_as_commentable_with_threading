class ActsAsCommentableUpgradeMigration < ActiveRecord::Migration
  def self.up
    rename_column :comments, :comment, :body
    add_column :comments, :subject, :string
    add_column :comments, :guest_name, :string, :default => ""
    add_column :comments, :guest_email, :string, :default => ""
    add_column :comments, :parent_id, :integer
    add_column :comments, :lft, :integer
    add_column :comments, :rgt, :integer
    add_column :comments, :updated_at, :datetime
    change_column :comments, :user_id, :integer, :null => true, :default => nil
    
    add_index :comments, :commentable_id
  end
  
  def self.down
    rename_column :comments, :body, :comment
    remove_column :comments, :subject
    remove_column :comments, :guest_name
    remove_column :comments, :guest_email
    remove_column :comments, :parent_id
    remove_column :comments, :lft
    remove_column :comments, :rgt
    remove_column :comments, :updated_at
    change_column :comments, :user_id, :integer, :null => false, :default => 0
    
    remove_index :comments, :commentable_id
  end
end
