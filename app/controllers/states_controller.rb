class StatesController < ApplicationController

  def upload_states
    # unless current_user.role == "admin"
    #   render json: { message: "You are not authorized!" }, status: :unprocessable_entity
    #   return
    # end

    file = params[:file]          #Object of ActionDispatch::Http::UploadedFile
    # pp "file", file

    if file.blank?
      render json: { message: "File is empty"}, status: :unprocessable_entity
      return
    end
    if file.size.zero?
      render json: { message: "File is empty/nothing in it"}, status: :unprocessable_entity
      return
    end
    file_path = save_file(file)
    # pp "File_path*****", file_path[1]

    StateImportJob.perform_later(file_path[1])

    render json: {message: "state upserted"}, status: :ok
  end

  private

  def save_file(saved_file)
    # pp saved_file
    # pp "saved_file", saved_file.class               # ActionDispatch::Http::UploadedFile
    timestamp = Time.now.strftime("%Y-%d-%m %H:%M:%S %Z")
    timestamp = timestamp.split(" ")[0].to_s
    # pp "class", timestamp.class
    
    dir = Rails.root.join("imports", "states_upload_#{timestamp}")  #/imports/states_upload_{timestamp}
    # pp dir                                                          # #<Pathname:/home/user10/Desktop/help-desk-x/imports/states_upload_2026-30-03>
    # pp "Dir class", dir.class # Pathname

    # Dir.mkdir(dir)
    FileUtils.mkdir_p(dir)
    
    path = dir.join(saved_file.original_filename)

    File.open(path, 'wb') do |file|
      file.write(saved_file.read)
    end

    path.to_s
    # pp "path", path.to_s          # "/home/user10/Desktop/help-desk-x/imports/states_upload_2026-30-03/state_csv.csv"
  end

end
