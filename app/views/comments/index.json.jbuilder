# json.array! @comments, partial: "comments/comment", as: :comment

if @comments.present?
  json.total_count @comments.count
  json.comments do
    json.array! @comments, partial: "comments/comment", as: :comment
  end
else
  json.status true
  json.total_count 0
  json.comments []
end