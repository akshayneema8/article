# frozen_string_literal: true

namespace :db do
  desc 'Seed development data with Faker: 1000+ users, 1000+ articles, comments, replies, follows'
  task seed_faker: :environment do
    require 'faker'

    puts 'Creating placeholder image...'
    placeholder_image = Rails.root.join('tmp', 'seed_placeholder.png').to_s
    FileUtils.mkdir_p(Rails.root.join('tmp'))
    png = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a].pack('C*') +
          [0x00, 0x00, 0x00, 0x0d].pack('C*') + 'IHDR' +
          [1, 1, 8, 2, 0, 0, 0].pack('NCCCCCC') +
          [0x00, 0x00, 0x00, 0x0c].pack('C*') + 'IDAT' +
          [0x08, 0xd7, 0x63, 0xf8, 0xcf, 0xc0, 0x00, 0x00, 0x03, 0x01, 0x01, 0x00].pack('C*') +
          [0x00, 0x00, 0x00, 0x00].pack('C*') + 'IEND' + [0xae, 0x42, 0x60, 0x82].pack('C*')
    File.binwrite(placeholder_image, png)
    placeholder_video = nil

    puts 'Creating users (1000)...'
    users = []
    1000.times do |i|
      users << User.find_or_create_by!(email: "user#{i + 1}@example.com") do |u|
        u.username = "user_#{i + 1}_#{SecureRandom.hex(2)}"
        u.password = 'password123'
        u.password_confirmation = 'password123'
      end
    end

    puts 'Creating articles (1000)...'
    articles = []
    1000.times do |i|
      author = users.sample
      article = Article.create!(
        user_id: author.id,
        title: Faker::Lorem.sentence(word_count: 3..8),
        body: Faker::Lorem.paragraphs(number: 2..5).join("\n\n")
      )
      article.image.attach(io: File.open(placeholder_image), filename: 'placeholder.png', content_type: 'image/png') if File.exist?(placeholder_image)
      article.video.attach(io: File.open(placeholder_video), filename: 'placeholder.webm', content_type: 'video/webm') if placeholder_video && File.exist?(placeholder_video)
      articles << article
    end

    puts 'Creating follows...'
    3000.times do
      follower = users.sample
      followed = users.sample
      next if follower.id == followed.id

      Follow.find_or_create_by!(follower_id: follower.id, followed_id: followed.id)
    end

    puts 'Creating comments and replies...'
    articles.each do |article|
      rand(2..8).times do
        comment = article.comments.create!(
          user_id: users.sample.id,
          body: Faker::Lorem.paragraph(sentence_count: 1..3),
          parent_id: nil
        )
        rand(0..4).times do
          article.comments.create!(
            user_id: users.sample.id,
            body: Faker::Lorem.paragraph(sentence_count: 1..2),
            parent_id: comment.id
          )
        end
      end
    end

    puts 'Creating reactions...'
    Article.limit(500).each do |article|
      users.sample(rand(1..5)).each do |user|
        next if article.reactions.exists?(user_id: user.id)

        article.reactions.create!(user_id: user.id, reaction_type: Reaction::REACTION_TYPES.sample)
      end
    end
    Comment.limit(500).each do |comment|
      users.sample(rand(0..3)).each do |user|
        next if comment.reactions.exists?(user_id: user.id)

        comment.reactions.create!(user_id: user.id, reaction_type: Reaction::REACTION_TYPES.sample)
      end
    end

    FileUtils.rm_f(placeholder_image) if File.exist?(placeholder_image)
    FileUtils.rm_f(placeholder_video) if placeholder_video && File.exist?(placeholder_video)

    puts "Done. Users: #{User.count}, Articles: #{Article.count}, Comments: #{Comment.count}, Follows: #{Follow.count}, Reactions: #{Reaction.count}"
  end
end
