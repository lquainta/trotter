namespace :trotter do
  desc "Make a rider an admin: bin/rails \"trotter:make_admin[username]\""
  task :make_admin, [ :username ] => :environment do |_task, args|
    user = User.find_by(username: args[:username].to_s.strip.downcase)
    abort "No rider named #{args[:username].inspect}." unless user

    user.update!(admin: true)
    puts "#{user.username} is now an admin."
  end

  desc "Take admin away from a rider: bin/rails \"trotter:remove_admin[username]\""
  task :remove_admin, [ :username ] => :environment do |_task, args|
    user = User.find_by(username: args[:username].to_s.strip.downcase)
    abort "No rider named #{args[:username].inspect}." unless user

    user.update!(admin: false)
    puts "#{user.username} is no longer an admin."
  end
end
