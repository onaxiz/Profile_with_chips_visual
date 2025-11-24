import Foundation
import SwiftUI

struct ProfileInfo {
    let name: String
    let role: String
    let description: String
    let portraitAssetName: String?
    let skills: [String]
    let contactLinks: [ProfileContactLink]
}

struct ProfileContactLink: Identifiable {
    let id = UUID()
    let title: String
    let iconName: String
    let url: URL
    let tintColor: Color
}

final class ProfileViewModel: ObservableObject {
    @Published private(set) var profile: ProfileInfo
    
    init(profile: ProfileInfo = ProfileViewModel.makeDefaultProfile()) {
        self.profile = profile
    }
    
    func updateSkills(_ skills: [String]) {
        profile = ProfileInfo(
            name: profile.name,
            role: profile.role,
            description: profile.description,
            portraitAssetName: profile.portraitAssetName,
            skills: skills,
            contactLinks: profile.contactLinks
        )
    }
    
    private static func makeDefaultProfile() -> ProfileInfo {
        let telegramLink: [ProfileContactLink]
        if let url = URL(string: ProfileConstants.telegramURLString) {
            telegramLink = [
                ProfileContactLink(
                    title: "Telegram",
                    iconName: "paperplane.fill",
                    url: url,
                    tintColor: .blue
                )
            ]
        } else {
            telegramLink = []
        }
        
        return ProfileInfo(
            name: "Евгения",
            role: "iOS Developer",
            description: "Создаю понятные интерфейсы и стабильные iOS-приложения",
            portraitAssetName: "portrait",
            skills: ProfileConstants.skills,
            contactLinks: telegramLink
        )
    }
}
