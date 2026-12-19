import Foundation

// Return nil for names. A malformed link must never become a catalogue search.
func spotifyPlaybackURI(_ input: String) throws -> String? {
  let invalid = SpotifyFailure(message: "Pass a playable Spotify URL or URI.")
  let uri: String
  if input.lowercased().hasPrefix("spotify:") {
    uri = input
  } else if input.range(of: #"^[a-zA-Z][a-zA-Z0-9+.-]*://"#, options: .regularExpression) != nil {
    guard let url = URLComponents(string: input),
      let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http",
      url.host?.lowercased() == "open.spotify.com",
      url.user == nil, url.password == nil, url.port == nil
    else { throw invalid }
    var parts = url.path.split(separator: "/")
    if parts.first?.hasPrefix("intl-") == true { parts.removeFirst() }
    if parts.first == "embed" { parts.removeFirst() }
    guard parts.count == 2 else { throw invalid }
    uri = "spotify:" + parts.joined(separator: ":")
  } else {
    return nil
  }
  guard validURI(uri) || uri == PlaybackContext.likedSongs.uri else { throw invalid }
  return uri
}

func spotifyDestination(for item: JSONObject) -> URL? {
  let uri: String
  if isLikedSongsPlaylist(item) || text(dict(item["target"])["kind"]) == "songs" {
    uri = PlaybackContext.likedSongs.uri
  } else {
    let playURI = text(item["play_uri"])
    uri = playURI.isEmpty ? text(item["uri"]) : playURI
  }
  guard validPlaybackURI(uri) else { return nil }
  return URL(string: isLikedSongsURI(uri) ? PlaybackContext.likedSongs.uri : uri)
}
