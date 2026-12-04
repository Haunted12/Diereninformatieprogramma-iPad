//
//  DiereninformatieprogrammaTests.swift
//  DiereninformatieprogrammaTests
//
//  Created by Tiemen Boersma on 18/11/2026.
//

import Foundation
import Testing
@testable import Diereninformatieprogramma

struct DiereninformatieprogrammaTests {

    @Test func decodesGroupsFromTheIndexResponse() throws {
        let json = """
        {"data":[{"id":1,"name":"Border Collie","photo_url":"http://127.0.0.1:8000/photos/Daggoe.png","intro":"De Border Collie","animals":[],"photos":[]},{"id":2,"name":"Katten","photo_url":null,"animals":[],"photos":[]}]}
        """.data(using: .utf8)!

        let groups = try JSONDecoder().decode(GroupsResponse.self, from: json).data

        #expect(groups.map(\.name) == ["Border Collie", "Katten"])
        #expect(groups[0].photoURL?.absoluteString == "http://127.0.0.1:8000/photos/Daggoe.png")
        #expect(groups[1].photoURL == nil)
    }

    @Test func decodesTheFieldsShownOnTheRasPage() throws {
        let json = """
        {"data":[{"id":1,"name":"Border Collie","photo_url":null,"intro":"Slimme herdershond","food":"Brokken en vlees","origin":"Schotland en Engeland","litter_size":6,"child_friendly":80,"endangered":0,"adult_from":2,"life_expectancy":13,"feeding":false,"entrance":false,"petting":true,"animals":[{"id":1,"name":"Max"}]}]}
        """.data(using: .utf8)!

        let group = try JSONDecoder().decode(GroupsResponse.self, from: json).data[0]

        #expect(group.intro == "Slimme herdershond")
        #expect(group.food == "Brokken en vlees")
        #expect(group.origin == "Schotland en Engeland")
        #expect(group.litterSize == 6)
        #expect(group.childFriendly == 80)
        #expect(group.endangered == 0)
        #expect(group.adultFrom == 2)
        #expect(group.lifeExpectancy == 13)
        #expect(group.petting)
        #expect(group.animals.map(\.name) == ["Max"])
    }

    @Test func pagesGroupsSixPerScreen() {
        let groups = (1...7).map { AnimalGroup(id: $0, name: "Groep \($0)", photoURL: nil) }

        #expect(GroupPages.pageCount(for: 0) == 0)
        #expect(GroupPages.pageCount(for: 6) == 1)
        #expect(GroupPages.pageCount(for: 7) == 2)
        #expect(GroupPages.groups(groups, on: 0).count == 6)
        #expect(GroupPages.groups(groups, on: 1).map(\.name) == ["Groep 7"])
    }

}
