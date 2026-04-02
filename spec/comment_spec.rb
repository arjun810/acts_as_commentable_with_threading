require File.expand_path('./spec_helper', File.dirname(__FILE__))

# Specs some of the behavior of awesome_nested_set although does so to demonstrate the use of this gem
describe Comment do
  before do
    @user = User.create!
    @comment = Comment.create!(:body => "Root comment", :user => @user)
  end

  describe "that is valid" do
    it "should have a user" do
      @comment.user.should_not be_nil
    end
    
    it "should have a body" do
      @comment.body.should_not be_nil
    end
  end
    
  it "should not have a parent if it is a root Comment" do
    @comment.parent.should be_nil
  end

  it "can have see how child Comments it has" do
    @comment.children.size.should == 0
  end

  it "can add child Comments" do
    grandchild = Comment.new(:body => "This is a grandchild", :user => @user)
    grandchild.save!
    grandchild.move_to_child_of(@comment)
    @comment.children.size.should == 1
  end    

  describe "after having a child added" do
    before do
      @child = Comment.create!(:body => "Child comment", :user => @user)
      @child.move_to_child_of(@comment)
    end
    
    it "can be referenced by its child" do    
      @child.parent.should == @comment
    end
    
    it "can see its child" do
      @comment.children.first.should == @child
    end
  end

  describe "finders" do
    describe "#find_comments_by_user" do
      before :each do
        @other_user = User.create!
        @user_comment = Comment.create!(:body => "Child comment", :user => @user)
        @non_user_comment = Comment.create!(:body => "Child comment", :user => @other_user)
        @comments = Comment.find_comments_by_user(@user)
      end

      it "should return all the comments created by the passed user" do
        @comments.should include(@user_comment)
      end
      
      it "should not return comments created by non-passed users" do
        @comments.should_not include(@non_user_comment)
      end
    end

    describe "#find_comments_for_commentable" do
      before :each do
        @other_user = User.create!
        @user_comment = Comment.create!(:body => 'from user', :commentable_type => @other_user.class.to_s, :commentable_id => @other_user.id, :user => @user)

        @other_comment = Comment.create!(:body => 'from other user', :commentable_type => @user.class.to_s, :commentable_id => @user.id, :user => @other_user)

        @comments = Comment.find_comments_for_commentable(@other_user.class, @other_user.id)
      end

      it "should return the comments for the passed commentable" do
        @comments.should include(@user_comment)
      end

      it "should not return the comments for non-passed commentables" do
        @comments.should_not include(@other_comment)
      end
    end
  end

  describe "guest comments" do
    it "can be created without a user" do
      comment = Comment.create!(:body => "Guest comment", :guest_name => "John Doe", :guest_email => "john@example.com")
      comment.user.should be_nil
      comment.guest_comment?.should be_true
    end

    it "requires guest_name when no user is present" do
      comment = Comment.new(:body => "Anonymous comment")
      comment.should_not be_valid
      comment.errors[:guest_name].should_not be_empty
    end

    it "returns guest_name as commenter_name for guest comments" do
      comment = Comment.create!(:body => "Guest comment", :guest_name => "Jane Smith")
      comment.commenter_name.should == "Jane Smith"
    end

    it "returns 'Anonymous' when no user and no guest_name" do
      comment = Comment.new(:body => "Test")
      comment.commenter_name.should == "Anonymous"
    end

    it "validates guest_email format when provided" do
      comment = Comment.new(:body => "Test", :guest_name => "John", :guest_email => "invalid-email")
      comment.should_not be_valid
      comment.errors[:guest_email].should_not be_empty
    end
  end

  describe "build_from with guest attributes" do
    before do
      @commentable = Commentable.create!
    end

    it "creates a guest comment when user_id is nil and guest attrs provided" do
      comment = Comment.build_from(@commentable, nil, "Guest comment here", :guest_name => "Visitor", :guest_email => "visitor@example.com")
      comment.save!
      comment.guest_comment?.should be_true
      comment.guest_name.should == "Visitor"
    end
  end
end
