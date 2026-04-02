class ActsAsCommentableGuestMigration < ActiveRecord::Migration
  def self.up
    add_column :comments, :guest_name, :string, :default => ""
    add_column :comments, :guest_email, :string, :default => ""
    
    change_column :comments, :user_id, :integer, :null => true, :default => nil
  end
  
  def self.down
    remove_column :comments, :guest_name
    remove_column :comments, :guest_email
    change_column :comments, :user_id, :integer, :null => false, :default => 0
  end
end
