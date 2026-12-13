class AttendancesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_event

  # Members join public events themselves. The creator of an event can also add
  # someone by email, which is how people get into private events.
  def create
    if params[:email].present?
      invite_by_email
    else
      join
    end
  end

  def destroy
    attendance = @event.attendances.find(params[:id])

    if attendance.attendee == current_user || @event.creator == current_user
      attendance.destroy
      destination = @event.visible_to?(current_user) ? @event : events_path
      redirect_to destination, notice: "#{attendance.attendee.name} is no longer attending.", status: :see_other
    else
      redirect_to @event, alert: "You can only remove yourself from an event.", status: :see_other
    end
  end

  private
    def set_event
      @event = Event.find(params[:event_id])
    end

    def join
      if @event.invite_only? && @event.creator != current_user
        redirect_to events_path, alert: "That event is invite only."
      else
        add_attendee(current_user, "You're on the list!")
      end
    end

    def invite_by_email
      return redirect_to(@event, alert: "Only the creator can invite people.") unless @event.creator == current_user

      user = User.find_by(email: params[:email].strip.downcase)
      return redirect_to(@event, alert: "Nobody has signed up with that email yet.") if user.nil?

      add_attendee(user, "#{user.name} has been added to the guest list.")
    end

    def add_attendee(user, message)
      attendance = @event.attendances.build(attendee: user)

      if attendance.save
        redirect_to @event, notice: message
      else
        redirect_to @event, alert: attendance.errors.full_messages.to_sentence
      end
    end
end
