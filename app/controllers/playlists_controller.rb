class PlaylistsController < ApplicationController
  before_action :authorize_request

  def index
    playlists = Playlist.where(user_id: @current_user_id)
    render json: playlists
  end

  def create
    playlist = Playlist.create!(
      name: params[:name],
      user_id: @current_user_id
    )
    render json: playlist
  end

  def show
    playlist = Playlist.find(params[:id])
    if playlist.user_id == @current_user_id
      playlist_songs = PlaylistSong.where(playlist_id: playlist.id)
      render json: { playlist: playlist, songs: playlist_songs }
    else
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end

  def add_song
    playlist = Playlist.find(params[:id])
    if playlist.user_id == @current_user_id
      playlist_song = PlaylistSong.create!(
        playlist_id: playlist.id,
        song_id: params[:song_id]
      )
      render json: playlist_song
    else
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end

  private

  def authorize_request
    auth_header = request.headers["Authorization"] || request.headers["HTTP_AUTHORIZATION"]
    token = auth_header&.split(" ")&.last&.strip
    if token.blank?
      return render json: { error: "Unauthorized" }, status: :unauthorized
    end
    decoded = JWT.decode(token, "SECRET_KEY", true, { algorithm: "HS256" })[0]
    @current_user_id = decoded["user_id"]
  rescue => e
    render json: { error: "Unauthorized" }, status: :unauthorized
  end
end
