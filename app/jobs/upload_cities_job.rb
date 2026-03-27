class UploadCitiesJob < ApplicationJob
  queue_as :default

  def perform(file)
    City.import(file)
  end
end
