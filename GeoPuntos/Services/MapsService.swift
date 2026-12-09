import Foundation
import UIKit
import CoreLocation

enum MapsProvider {
    case apple
    case google
    case waze
}

struct MapsService {
    static func open(_ point: GeoPoint, in provider: MapsProvider) {
        switch provider {
        case .apple:
            openAppleMaps(point)
        case .google:
            openGoogleMaps(point)
        case .waze:
            openWaze(point)
        }
    }

    private static func openAppleMaps(_ point: GeoPoint) {
        if let url = point.mapsURLApple {
            UIApplication.shared.open(url)
        }
    }

    private static func openGoogleMaps(_ point: GeoPoint) {
        // Try native Google Maps app first
        let appURLString = "comgooglemaps://?center=\(point.latitude),\(point.longitude)&q=\(point.latitude),\(point.longitude)&zoom=16"
        if let appURL = URL(string: appURLString),
           UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
            return
        }
        // Fallback to web
        if let webURL = point.mapsURLGoogle {
            UIApplication.shared.open(webURL)
        }
    }

    private static func openWaze(_ point: GeoPoint) {
        // Waze deep link starts navigation directly
        let appURLString = "waze://?ll=\(point.latitude),\(point.longitude)&navigate=yes"
        if let appURL = URL(string: appURLString),
           UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
            return
        }
        // Fallback to web
        if let webURL = URL(string: "https://waze.com/ul?ll=\(point.latitude),\(point.longitude)&navigate=yes") {
            UIApplication.shared.open(webURL)
        }
    }

    /// Starts turn-by-turn navigation in Apple Maps.
    /// On iOS 17+, this works offline if the user downloaded the region for offline use.
    static func startNavigation(_ point: GeoPoint) {
        var components = URLComponents(string: "http://maps.apple.com/")
        components?.queryItems = [
            URLQueryItem(name: "daddr", value: "\(point.latitude),\(point.longitude)"),
            URLQueryItem(name: "dirflg", value: "d")
        ]
        if let url = components?.url {
            UIApplication.shared.open(url)
        }
    }

    static func appleMapsLink(_ point: GeoPoint) -> String {
        point.mapsURLApple?.absoluteString ?? ""
    }

    static func googleMapsLink(_ point: GeoPoint) -> String {
        point.mapsURLGoogle?.absoluteString ?? ""
    }

    static func wazeLink(_ point: GeoPoint) -> String {
        "https://waze.com/ul?ll=\(point.latitude),\(point.longitude)&navigate=yes"
    }
}