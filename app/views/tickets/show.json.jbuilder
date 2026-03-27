json.partial! "tickets/ticket", ticket: @ticket

json.auditted_logs @auditted do |log|
    json.acion log.action
    json.user_id log.user_id

    temp = JSON.parse(log.changes_made)
    if temp["message"]
        json.message temp["message"]
    else
        arr = []
        temp.each do |change, value|
            if change == "created_at" || change == "updated_at"
                next
            end
            # arr << "#{change} => from: #{value[0]}, to: #{value[1]}"
            arr << {
                field: change,
                from: value[0],
                to: value[1]
            }
        end
        json.changes_made arr
    end
    # what_changed = JSON.parse(log.changes_made)
    # pp what_changed               #hash
    # {
    #     "title"=>["Users controller had issue", "User model had issue"],
    #     "description"=>["Users control had issue fix it ASAP", "User models had issue fix it ASAP"],
    #     "priority"=>["high", "urgent"],
    #     "updated_at"=>["2026-03-24T06:09:37.936Z", "2026-03-24T06:10:24.513Z"]
    # }

    # IMPORTANT
    # what_changed.each do |change|       #change.class = array
    #     if change[0] == "updated_at"
    #         break
    #     else
    #         # pp json.what_changed "#{change[0]} => #{change[1][1]}"
    #     end
    # end

    # pp change
    # ["title", ["Users controller had issue", "User model had issue"]]
    # ["description", ["Users control had issue fix it ASAP", "User models had issue fix it ASAP"]]
    # ["priority", ["high", "urgent"]]

    # pp "change", "#{change[0]} => #{change[1][1]}"
    # "title => User model had issue"
    # "description => User models had issue fix it ASAP"
    # "priority => urgent"


    updated_at = JSON.parse(log.changes_made)
    updated_at.each do |change|
        if change[0] == "updated_at"
            json.timestamp change[1][1]
        end
    end
end
