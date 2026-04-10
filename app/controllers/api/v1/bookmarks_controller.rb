module Api
  module V1
    class BookmarksController < ApplicationController
      def create
        unless current_user.attendee?
          return render json: { error: 'Only attendees can bookmark events.' }, status: :forbidden
        end
        bookmark = current_user.bookmarks.build(event_id: params[:event_id])
        if bookmark.save
          render json: { success: true, bookmark: bookmark }, status: :created
        else
          render json: { error: bookmark.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/events/:event_id/bookmark
      def destroy
        bookmark = current_user.bookmarks.find(params[:id])
        if bookmark.destroy
          render json: { success: true }
        else
          render json: { error: 'Failed to remove bookmark.' }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/bookmarks
      def index
        bookmarks = current_user.bookmarks.includes(:event)
        render json: bookmarks.map { |b| { id: b.id, event: b.event } }
      end
    end
  end
end
