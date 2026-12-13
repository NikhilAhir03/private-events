class EventsController < ApplicationController
  before_action :authenticate_user!, except: %i[ index show ]
  before_action :set_event, only: %i[ show edit update destroy ]
  before_action :require_visible, only: :show
  before_action :require_creator, only: %i[ edit update destroy ]

  def index
    events = Event.visible_to(current_user).includes(:creator)
    @upcoming_events = events.upcoming
    @past_events = events.past
  end

  def show
    @attendances = @event.attendances.includes(:attendee)
    @my_attendance = @attendances.find { |attendance| attendance.attendee == current_user }
  end

  def new
    @event = current_user.created_events.build(date: 1.week.from_now.change(hour: 19))
  end

  def create
    @event = current_user.created_events.build(event_params)

    if @event.save
      redirect_to @event, notice: "Your event has been created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @event.update(event_params)
      redirect_to @event, notice: "Your event has been updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @event.destroy
    redirect_to events_path, notice: "The event was deleted.", status: :see_other
  end

  private
    def set_event
      @event = Event.find(params[:id])
    end

    def require_visible
      return if @event.visible_to?(current_user)

      redirect_to events_path, alert: "That event is private."
    end

    def require_creator
      return if @event.creator == current_user

      redirect_to events_path, alert: "Only the person who created an event can change it."
    end

    def event_params
      params.expect(event: [ :title, :description, :location, :date, :invite_only ])
    end
end
