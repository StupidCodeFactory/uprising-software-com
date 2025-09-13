class CreateInquiries < ActiveRecord::Migration[8.0]
  def change
    create_table :inquiries do |t|
      t.string :name, null: false
      t.string :company
      t.string :email, null: false
      t.string :phone
      t.string :project_type
      t.string :budget_range
      t.text :message
      t.string :status, default: 'new'
      t.json :utm_params
      t.string :ip_address

      t.timestamps
    end

    add_index :inquiries, :email
    add_index :inquiries, :status
    add_index :inquiries, :created_at
  end
end