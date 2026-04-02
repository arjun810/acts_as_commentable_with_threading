class Comment < ActiveRecord::Base
  acts_as_nested_set :scope => [:commentable_id, :commentable_type]
  
  validates_presence_of :body
  validates_presence_of :user, :if => :user_required?
  validates_presence_of :guest_name, :if => :guest_comment?
  validates_format_of :guest_email, :with => /\A[^\s]+@[^\s]+\z/, :allow_blank => true
  
  # NOTE: install the acts_as_votable plugin if you 
  # want user to vote on the quality of comments.
  #acts_as_voteable
  
  # NOTE: Comments belong to a user
  belongs_to :user
  
  # Helper class method that allows you to build a comment
  # by passing a commentable object, a user_id, and comment text
  # example in readme
  def self.build_from(obj, user_id_or_opts, comment = nil, opts = {})
    c = self.new
    c.commentable_id = obj.id 
    c.commentable_type = obj.class.base_class.name 
    c.body = comment 

    if user_id_or_opts.is_a?(Hash)
      opts = user_id_or_opts
      c.guest_name = opts[:guest_name] if opts[:guest_name]
      c.guest_email = opts[:guest_email] if opts[:guest_email]
    else
      c.user_id = user_id_or_opts unless user_id_or_opts.nil?
      c.guest_name = opts[:guest_name] if opts[:guest_name]
      c.guest_email = opts[:guest_email] if opts[:guest_email]
    end

    c
  end
  
  #helper method to check if a comment has children
  def has_children?
    self.children.size > 0 
  end
  
  # Helper class method to lookup all comments assigned
  # to all commentable types for a given user.
  scope :find_comments_by_user, lambda { |user|
    where(:user_id => user.id).order('created_at DESC')
  }

  # Helper class method to look up all comments for 
  # commentable class name and commentable id.
  scope :find_comments_for_commentable, lambda { |commentable_str, commentable_id|
    where(:commentable_type => commentable_str.to_s, :commentable_id => commentable_id).order('created_at DESC')
  }

  # Helper class method to look up a commentable object
  # given the commentable class name and id 
  def self.find_commentable(commentable_str, commentable_id)
    commentable_str.constantize.find(commentable_id)
  end

  def commenter_name
    user.try(:name) || guest_name.presence || "Anonymous"
  end

  def guest_comment?
    user_id.nil?
  end

  def user_required?
    !guest_comment? && guest_name.blank?
  end
end
