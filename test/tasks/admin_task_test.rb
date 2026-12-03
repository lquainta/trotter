require "test_helper"
require "rake"

class AdminTaskTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks if Rake::Task.tasks.none? { |task| task.name == "trotter:make_admin" }
    %w[ trotter:make_admin trotter:remove_admin ].each { |name| Rake::Task[name].reenable }
  end

  test "make_admin and remove_admin turn admin on and off" do
    assert_output(/newcomer is now an admin/) { Rake::Task["trotter:make_admin"].invoke("NewComer") }
    assert users(:newcomer).reload.admin?

    assert_output(/newcomer is no longer an admin/) { Rake::Task["trotter:remove_admin"].invoke("newcomer") }
    assert_not users(:newcomer).reload.admin?
  end

  test "make_admin stops when there's no such rider" do
    assert_raises(SystemExit) do
      assert_output(nil, /No rider named "nobody"/) { Rake::Task["trotter:make_admin"].invoke("nobody") }
    end
  end

  test "signing up never makes an admin" do
    assert_not User.create!(username: "brand_new", password: "password123").admin?
  end
end
