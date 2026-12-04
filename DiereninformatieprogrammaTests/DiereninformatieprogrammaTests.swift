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

    @Test func pagesGroupsSixPerScreen() {
        let groups = (1...7).map { AnimalGroup(id: $0, name: "Groep \($0)", photoURL: nil) }

        #expect(GroupPages.pageCount(for: 0) == 0)
        #expect(GroupPages.pageCount(for: 6) == 1)
        #expect(GroupPages.pageCount(for: 7) == 2)
        #expect(GroupPages.groups(groups, on: 0).count == 6)
        #expect(GroupPages.groups(groups, on: 1).map(\.name) == ["Groep 7"])
    }

}
