//
//  AnimalGroup.swift
//  Diereninformatieprogramma
//

import Foundation

struct GroupsResponse: Decodable {
    let data: [AnimalGroup]
}

struct AnimalGroup: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let photoURL: URL?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case photoURL = "photo_url"
    }

    init(id: Int, name: String, photoURL: URL?) {
        self.id = id
        self.name = name
        self.photoURL = photoURL
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        let rawPhotoURL = try container.decodeIfPresent(String.self, forKey: .photoURL)
        if let rawPhotoURL, !rawPhotoURL.isEmpty {
            photoURL = URL(string: rawPhotoURL)
        } else {
            photoURL = nil
        }
    }
}

enum GroupPages {
    static let pageSize = 6

    static func pageCount(for groupCount: Int) -> Int {
        guard groupCount > 0 else { return 0 }
        return (groupCount + pageSize - 1) / pageSize
    }

    static func groups(_ groups: [AnimalGroup], on page: Int) -> [AnimalGroup] {
        let start = page * pageSize
        guard start < groups.count else { return [] }
        let end = min(start + pageSize, groups.count)
        return Array(groups[start..<end])
    }
}
