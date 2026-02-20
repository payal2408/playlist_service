class CreatePlaylistSongs < ActiveRecord::Migration[8.1]
  def change
    create_table :playlist_songs do |t|
      t.references :playlist, null: false, foreign_key: true
      t.integer :song_id

      t.timestamps
    end
  end
end
