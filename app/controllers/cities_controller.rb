class CitiesController < ApplicationController

  def upload_cities
    unless current_user.role == "admin"
      render json: { message: "You're not authorized" }
      return
    end
    begin
      UploadCitiesJob.perform_later(params[:file])
    rescue => e
      puts "Error occured while uploading cities from csv #{e.message}"
    end
  end

end
