# Points the generated foreign keys at the right tables, makes events private by
# default and stops a member from attending the same event twice.
def edit(pattern)
  path = Dir[pattern].first or abort("No migration matches #{pattern}")
  text = File.read(path)
  yield text
  File.write(path, text)
end

edit("db/migrate/*_create_events.rb") do |text|
  text.sub!("t.references :creator, null: false, foreign_key: true",
            "t.references :creator, null: false, foreign_key: { to_table: :users }") or abort("creator not found")
  text.sub!("t.boolean :invite_only", "t.boolean :invite_only, null: false, default: true") or abort("invite_only not found")
end

edit("db/migrate/*_create_attendances.rb") do |text|
  text.sub!("t.references :attendee, null: false, foreign_key: true",
            "t.references :attendee, null: false, foreign_key: { to_table: :users }") or abort("attendee not found")
  text.sub!("t.references :attended_event, null: false, foreign_key: true",
            "t.references :attended_event, null: false, foreign_key: { to_table: :events }") or abort("event not found")
  text.sub!(/^    end\n/, "    end\n    add_index :attendances, %i[attendee_id attended_event_id], unique: true\n") or abort("end not found")
end
