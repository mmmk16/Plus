import Foundation
import Testing
@testable import Plus

@MainActor
struct HomePhotoStoreTests {
    private let photo = TestImage.jpegData(width: 300, height: 200)

    @Test func 作ると保存済みの写真を読み込む() {
        let store = HomePhotoStore(service: MockHomePhotoService(imageData: photo))
        #expect(store.image != nil)
        #expect(store.errorMessage == nil)
    }

    @Test func 保存済みの写真がなければ写真はない() {
        let store = HomePhotoStore(service: MockHomePhotoService())
        #expect(store.image == nil)
        #expect(store.errorMessage == nil)
    }

    @Test func 写真を設定すると表示用の写真が入る() async {
        let service = MockHomePhotoService()
        let store = HomePhotoStore(service: service)
        await store.setImage(from: photo)
        #expect(store.image != nil)
        #expect(service.imageData == photo)
    }

    @Test func 写真を外すと写真がなくなる() async {
        let service = MockHomePhotoService(imageData: photo)
        let store = HomePhotoStore(service: service)
        store.remove()
        #expect(store.image == nil)
        #expect(service.imageData == nil)
    }

    @Test func 保存に失敗するとエラーを知らせ写真は変わらない() async {
        let service = MockHomePhotoService()
        let store = HomePhotoStore(service: service)
        service.shouldFail = true
        await store.setImage(from: photo)
        #expect(store.image == nil)
        #expect(store.errorMessage != nil)
    }

    @Test func 外すのに失敗するとエラーを知らせ写真は残る() {
        let service = MockHomePhotoService(imageData: photo)
        let store = HomePhotoStore(service: service)
        service.shouldFail = true
        store.remove()
        #expect(store.image != nil)
        #expect(store.errorMessage != nil)
    }

    @Test func 成功するとエラーが消える() async {
        let service = MockHomePhotoService()
        let store = HomePhotoStore(service: service)
        service.shouldFail = true
        await store.setImage(from: photo)
        service.shouldFail = false
        await store.setImage(from: photo)
        #expect(store.errorMessage == nil)
    }

    @Test func 読み込みに失敗するとエラーを知らせる() {
        let service = MockHomePhotoService(imageData: photo)
        service.shouldFail = true
        let store = HomePhotoStore(service: service)
        #expect(store.image == nil)
        #expect(store.errorMessage != nil)
    }
}
