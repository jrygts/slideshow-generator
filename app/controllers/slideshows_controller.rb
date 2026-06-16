# frozen_string_literal: true

class SlideshowsController < ApplicationController
  before_action :set_slideshow, only: %i[show edit update destroy generate status regenerate]

  def index
    @slideshows = current_user.slideshows.recent
  end

  def new
    @slideshow = current_user.slideshows.build(num_slides: 7, tone: Slidesmith::TONE_PRESETS.first)
  end

  def create
    @slideshow = current_user.slideshows.build(slideshow_params)
    @slideshow.status = "draft"

    unless current_user.using_own_api_key? || current_user.can_generate_with_shared_key?
      flash.now[:alert] = "Monthly generation limit reached. Add your OpenRouter API key in Settings."
      return render :new, status: :unprocessable_entity
    end

    if @slideshow.save
      enqueue_generation!
      redirect_to status_slideshow_path(@slideshow)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    redirect_to edit_slideshow_path(@slideshow) unless @slideshow.generating?
  end

  def edit
    if @slideshow.generating?
      redirect_to status_slideshow_path(@slideshow)
    elsif @slideshow.failed? && @slideshow.slides.empty?
      redirect_to new_slideshow_path, alert: @slideshow.generation_error
    end
  end

  def update
    if params[:slide_action]
      handle_slide_action
    elsif @slideshow.update(slideshow_update_params)
      respond_to do |format|
        format.html { redirect_to edit_slideshow_path(@slideshow), notice: "Saved." }
        format.turbo_stream { head :ok }
        format.json { render json: { status: "ok", slides: @slideshow.slides } }
      end
    else
      respond_to do |format|
        format.html { render :edit, status: :unprocessable_entity }
        format.turbo_stream { head :unprocessable_entity }
        format.json { render json: { errors: @slideshow.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @slideshow.destroy
    redirect_to slideshows_path, notice: "Slideshow deleted."
  end

  def generate
    unless current_user.using_own_api_key? || current_user.can_generate_with_shared_key?
      redirect_to edit_slideshow_path(@slideshow), alert: "Monthly generation limit reached. Add your OpenRouter API key in Settings."
      return
    end

    @slideshow.update!(slideshow_params)
    enqueue_generation!
    redirect_to status_slideshow_path(@slideshow)
  end

  def regenerate
    unless current_user.using_own_api_key? || current_user.can_generate_with_shared_key?
      redirect_to edit_slideshow_path(@slideshow), alert: "Monthly generation limit reached. Add your OpenRouter API key in Settings."
      return
    end

    enqueue_generation!
    redirect_to status_slideshow_path(@slideshow), notice: "Regenerating your slideshow..."
  end

  def status
    if @slideshow.ready? && @slideshow.slides.any?
      redirect_to edit_slideshow_path(@slideshow), notice: "Your slideshow is ready!"
    elsif @slideshow.failed?
      render :status
    else
      render :status
    end
  end

  private

  def set_slideshow
    @slideshow = current_user.slideshows.find(params[:id])
  end

  def slideshow_params
    params.require(:slideshow).permit(:topic, :tone, :custom_tone, :num_slides, :extra_context).tap do |permitted|
      if permitted[:tone] == "custom" && permitted[:custom_tone].present?
        permitted[:tone] = permitted.delete(:custom_tone)
      else
        permitted.delete(:custom_tone)
      end
    end
  end

  def slideshow_update_params
    source = params.require(:slideshow)
    attrs = source.permit(:title, :suggested_caption)

    if source[:slides_json].present?
      slides = source[:slides_json]
      slides = slides.values if slides.respond_to?(:values) && !slides.is_a?(Array)
      attrs[:slides_json] = slides
    end

    attrs
  end

  def enqueue_generation!
    @slideshow.mark_generating!
    GenerateSlideshowJob.perform_later(@slideshow.id)
  end

  def handle_slide_action
    slides = @slideshow.slides
    index = params[:slide_index].to_i

    case params[:slide_action]
    when "add"
      slides << Slidesmith::SlideData.blank_slide(order: slides.size + 1)
    when "duplicate"
      return head :unprocessable_entity unless slides[index]

      copy = slides[index].deep_dup
      copy["id"] = SecureRandom.uuid
      slides.insert(index + 1, copy)
    when "delete"
      return head :unprocessable_entity if slides.size <= 1

      slides.delete_at(index)
    when "move_up"
      return head :ok if index.zero?

      slides[index - 1], slides[index] = slides[index], slides[index - 1]
    when "move_down"
      return head :ok if index >= slides.size - 1

      slides[index + 1], slides[index] = slides[index], slides[index + 1]
    else
      return head :bad_request
    end

    @slideshow.slides_json = Slidesmith::SlideData.normalize_array(slides)
    @slideshow.save!

    redirect_to edit_slideshow_path(@slideshow, slide: [index, slides.size - 1].min)
  end
end