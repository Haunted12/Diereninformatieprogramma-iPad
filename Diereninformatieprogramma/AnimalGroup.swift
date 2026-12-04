//
//  AnimalGroup.swift
//  Diereninformatieprogramma
//

import Foundation

struct GroupsResponse: Decodable {
    let data: [AnimalGroup]
}

struct GroupAnimal: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
}

struct AnimalGroup: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let photoURL: URL?
    let intro: String
    let food: String
    let origin: String
    let litterSize: Int
    let childFriendly: Int
    let endangered: Int
    let adultFrom: Int
    let lifeExpectancy: Int
    let feeding: Bool
    let entrance: Bool
    let petting: Bool
    let animals: [GroupAnimal]

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case photoURL = "photo_url"
        case intro
        case food
        case origin
        case litterSize = "litter_size"
        case childFriendly = "child_friendly"
        case endangered
        case adultFrom = "adult_from"
        case lifeExpectancy = "life_expectancy"
        case feeding
        case entrance
        case petting
        case animals
    }

    init(
        id: Int,
        name: String,
        photoURL: URL?,
        intro: String = "",
        food: String = "",
        origin: String = "",
        litterSize: Int = 0,
        childFriendly: Int = 0,
        endangered: Int = 0,
        adultFrom: Int = 0,
        lifeExpectancy: Int = 0,
        feeding: Bool = false,
        entrance: Bool = false,
        petting: Bool = false,
        animals: [GroupAnimal] = []
    ) {
        self.id = id
        self.name = name
        self.photoURL = photoURL
        self.intro = intro
        self.food = food
        self.origin = origin
        self.litterSize = litterSize
        self.childFriendly = childFriendly
        self.endangered = endangered
        self.adultFrom = adultFrom
        self.lifeExpectancy = lifeExpectancy
        self.feeding = feeding
        self.entrance = entrance
        self.petting = petting
        self.animals = animals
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
        intro = try container.decodeIfPresent(String.self, forKey: .intro) ?? ""
        food = try container.decodeIfPresent(String.self, forKey: .food) ?? ""
        origin = try container.decodeIfPresent(String.self, forKey: .origin) ?? ""
        litterSize = try container.decodeIfPresent(Int.self, forKey: .litterSize) ?? 0
        childFriendly = try container.decodeIfPresent(Int.self, forKey: .childFriendly) ?? 0
        endangered = try container.decodeIfPresent(Int.self, forKey: .endangered) ?? 0
        adultFrom = try container.decodeIfPresent(Int.self, forKey: .adultFrom) ?? 0
        lifeExpectancy = try container.decodeIfPresent(Int.self, forKey: .lifeExpectancy) ?? 0
        feeding = try container.decodeIfPresent(Bool.self, forKey: .feeding) ?? false
        entrance = try container.decodeIfPresent(Bool.self, forKey: .entrance) ?? false
        petting = try container.decodeIfPresent(Bool.self, forKey: .petting) ?? false
        animals = try container.decodeIfPresent([GroupAnimal].self, forKey: .animals) ?? []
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
