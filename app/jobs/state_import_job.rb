class StateImportJob < ApplicationJob
  queue_as :default

  def perform(file_path)
    data = parse_file(file_path)
    # pp "data", data               # Array of json which has name, state_code

    states = data.map do |row|
      {
        name: row["name"],
        state_code: row["state_code"],
        created_at: Time.current,
        updated_at: Time.current
      }
    end
    # pp "states", states
    
    # pp "stated upserting"
    State.upsert_all(states, unique_by: :state_code)
    # pp "finished upserted"
  end

  def parse_file(file_path)
    xlsx = Roo::Spreadsheet.open(file_path)
    # pp "Spreadsheet columns: #{xlsx.row(1)}"          # "Spreadsheet columns: [\"name\", \"state_code\"]"
    # pp "Xlsx", xlsx                                   # xlsx => Object of Roo::Excelx 
    sheet = xlsx.sheet(0)

    headers = sheet.row(1).map(&:downcase)              # Row = 1; name, state_code (column)

    # Start from 2nd row till last_row
    (2..sheet.last_row).map do |i|            
      Hash[[headers, sheet.row(i)].transpose]
    end
  end
end
