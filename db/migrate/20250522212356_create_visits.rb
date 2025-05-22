class CreateVisits < ActiveRecord::Migration[8.0]
  def change
    create_table :visits do |t|
      t.string :page_path
      t.string :user_ip

      t.timestamps
    end
  end
end
