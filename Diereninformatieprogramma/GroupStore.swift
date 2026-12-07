//
//  GroupStore.swift
//  Diereninformatieprogramma
//

import Foundation

@Observable
final class GroupStore {
    static let groupsURL = URL(string: "http://172.16.49.170:8000/api/groups")!

    private(set) var groups: [AnimalGroup] = []
    private(set) var isLoading = false
    private(set) var loadFailed = false

    private let session: URLSession
    private let groupsURL: URL

    init(groups: [AnimalGroup] = [], session: URLSession = .shared, groupsURL: URL = GroupStore.groupsURL) {
        self.groups = groups
        self.session = session
        self.groupsURL = groupsURL
    }

    func load() async {
        isLoading = true
        loadFailed = false
        defer { isLoading = false }

        do {
            var request = URLRequest(url: groupsURL)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Accept")

            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                loadFailed = true
                groups = []
                return
            }

            groups = try JSONDecoder().decode(GroupsResponse.self, from: data).data
        } catch {
            loadFailed = true
            groups = []
        }
    }
}
