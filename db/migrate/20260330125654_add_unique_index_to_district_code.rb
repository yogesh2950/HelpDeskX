class AddUniqueIndexToDistrictCode < ActiveRecord::Migration[8.1]
  def change
    add_index :cities, :district_code, unique: true
  end
end
