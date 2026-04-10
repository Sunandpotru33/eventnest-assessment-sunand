require 'rails_helper'

describe Api::V1::BookmarksController, type: :request do
  let(:attendee) { User.create!(name: 'Attendee', email: 'attendee@example.com', password: 'password', role: 'attendee') }
  let(:organizer) { User.create!(name: 'Organizer', email: 'org@example.com', password: 'password', role: 'organizer') }
  let(:event) { Event.create!(title: 'Test Event', user: organizer, description: 'desc', category: 'cat', starts_at: Time.now, ends_at: Time.now + 1.hour) }

  def auth_headers(user)
    token = user.generate_jwt
    { "Authorization" => "Bearer #{token}" }
  end

  describe 'POST #create' do
    it 'allows attendee to bookmark event' do
      expect {
        post "/api/v1/bookmarks", params: { event_id: event.id }, headers: auth_headers(attendee)
      }.to change(Bookmark, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it 'prevents duplicate bookmarks' do
      Bookmark.create!(user: attendee, event: event)
      expect {
        post "/api/v1/bookmarks", params: { event_id: event.id }, headers: auth_headers(attendee)
      }.not_to change(Bookmark, :count)
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'prevents non-attendee from bookmarking' do
      post "/api/v1/bookmarks", params: { event_id: event.id }, headers: auth_headers(organizer)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe 'DELETE #destroy' do
    it 'removes a bookmark' do
      bookmark = Bookmark.create!(user: attendee, event: event)
      expect {
        delete "/api/v1/bookmarks/#{bookmark.id}", headers: auth_headers(attendee)
      }.to change(Bookmark, :count).by(-1)
      expect(response).to have_http_status(:success)
    end
  end

  describe 'GET #index' do
    it 'lists user bookmarks' do
      Bookmark.create!(user: attendee, event: event)
      get "/api/v1/bookmarks", headers: auth_headers(attendee)
      expect(response).to have_http_status(:success)
      expect(JSON.parse(response.body).length).to eq(1)
    end
  end
end
