class CreateBlogPosts < ActiveRecord::Migration[8.0]
  def change
    create_table :blog_posts do |t|
      t.string :title, null: false
      t.string :slug, null: false
      t.text :content
      t.text :excerpt
      t.string :featured_image
      t.string :category
      t.json :seo_metadata
      t.string :status, default: 'draft'
      t.datetime :published_at
      t.integer :views_count, default: 0

      t.timestamps
    end

    add_index :blog_posts, :slug, unique: true
    add_index :blog_posts, :status
    add_index :blog_posts, :category
    add_index :blog_posts, :published_at
    add_index :blog_posts, :views_count
  end
end