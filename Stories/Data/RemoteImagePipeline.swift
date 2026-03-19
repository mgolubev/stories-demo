//
//  RemoteImagePipeline.swift
//  Stories
//
//  Created by Michael Golubev on 19.03.2026.
//

import Foundation

actor RemoteImagePipeline {
    static let shared = RemoteImagePipeline()

    private let memoryCache = NSCache<NSURL, NSData>()
    private let urlCache: URLCache
    private let session: URLSession
    private var inFlightRequests: [URL: Task<Data, Error>] = [:]

    init() {
        let cache = URLCache(
            memoryCapacity: 60 * 1024 * 1024,
            diskCapacity: 250 * 1024 * 1024
        )
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = cache
        configuration.requestCachePolicy = .returnCacheDataElseLoad

        self.urlCache = cache
        self.session = URLSession(configuration: configuration)
        self.memoryCache.countLimit = 200
        self.memoryCache.totalCostLimit = 60 * 1024 * 1024
    }

    func data(for url: URL) async throws -> Data {
        let key = url as NSURL
        if let cachedData = memoryCache.object(forKey: key) {
            return cachedData as Data
        }

        let request = URLRequest(
            url: url,
            cachePolicy: .returnCacheDataElseLoad,
            timeoutInterval: 30
        )

        if let cachedResponse = urlCache.cachedResponse(for: request) {
            let data = cachedResponse.data
            storeInMemory(data, for: key)
            return data
        }

        if let existingRequest = inFlightRequests[url] {
            let data = try await existingRequest.value
            storeInMemory(data, for: key)
            return data
        }

        let requestTask = Task<Data, Error> {
            let (data, response) = try await self.session.data(for: request)
            let cachedResponse = CachedURLResponse(response: response, data: data)
            self.urlCache.storeCachedResponse(cachedResponse, for: request)
            return data
        }

        inFlightRequests[url] = requestTask

        do {
            defer { inFlightRequests[url] = nil }

            let data = try await requestTask.value
            storeInMemory(data, for: key)
            return data
        } catch {
            throw error
        }
    }

    private func storeInMemory(_ data: Data, for key: NSURL) {
        memoryCache.setObject(data as NSData, forKey: key, cost: data.count)
    }
}
