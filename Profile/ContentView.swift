//
//  ContentView.swift
//  Profile
//
//  Created by Евгения Максимова on 16.11.2025.
//

import SwiftUI
import UIKit

enum ProfileConstants {
    static let gradientColors = [
        Color(hex: 0xCFE2FF),
        Color(hex: 0xB0C4FF),
        Color(hex: 0x8BB7FF)
    ]
    
    static let skills = [
        "SwiftUI",
        "UIKit",
        "Design systems",
        "UI-анимации",
        "CoreData",
        "MapKit",
        "AR-Kit"
    ]
    
    static let telegramURLString = "https://t.me/onaxiz"
}

enum ProfileTypography {
    static let name = Font.system(size: 26, weight: .semibold, design: .rounded)
    static let role = Font.system(size: 18, weight: .medium, design: .rounded)
    static let description = Font.system(size: 15, weight: .regular, design: .rounded)
    static let button = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let skill = Font.system(size: 13, weight: .medium, design: .rounded)
}

enum ProfileColors {
    static let primaryText = Color(hex: 0x1E1F3F)
    static let secondaryText = Color(hex: 0x4E5476)
    static let tertiaryText = Color(hex: 0x5C6B8E)
    static let skillBackground = Color.white.opacity(0.75)
}

struct ContentView: View {
    @StateObject private var viewModel = ProfileViewModel()
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: ProfileConstants.gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ).ignoresSafeArea()


            GlassCardView(profile: viewModel.profile)
                .padding(.horizontal, 24)
        }
    }
    
}

struct GlassCardView: View {
    let profile: ProfileInfo
    @State private var hasAppeared = false
    @State private var pulse = false
    
    var body: some View {
        VStack(spacing: 16) {
            headerSection
            skillsSection
            contactButton
        }
        .padding(24)
        .background(glassBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 12)
        .scaleEffect(hasAppeared ? 1 : 0.94)
        .opacity(hasAppeared ? 1 : 0)
        .animation(.spring(response: 0.55, dampingFraction: 0.8), value: hasAppeared)
        .onAppear {
            hasAppeared = true
            pulse = true
        }
    }
    
    private var headerSection: some View {
        Group {
            portraitView
            Text(profile.name)
                .font(ProfileTypography.name)
                .foregroundColor(ProfileColors.primaryText)
            Text(profile.role)
                .font(ProfileTypography.role)
                .foregroundColor(ProfileColors.secondaryText)
            Text(profile.description)
                .font(ProfileTypography.description)
                .multilineTextAlignment(.center)
                .foregroundColor(ProfileColors.tertiaryText)
        }
    }
    
    private var portraitView: some View {
        Group {
            if let assetName = profile.portraitAssetName,
               let image = UIImage(named: assetName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 120)
                    .shadow(radius: 8)
            } else {
                Image(systemName: "person.fill")
                    .font(.system(size: 60))
                    .foregroundColor(ProfileColors.primaryText.opacity(0.85))
            }
        }
    }
    
    private var skillsSection: some View {
        FlowLayout(spacing: 8, lineSpacing: 8) {
            ForEach(Array(profile.skills.enumerated()), id: \.offset) { index, skill in
                Skill(text: skill)
                    .opacity(hasAppeared ? 1 : 0)
                    .offset(y: hasAppeared ? 0 : 10)
                    .animation(
                        .easeOut(duration: 0.4).delay(0.05 * Double(index)),
                        value: hasAppeared
                    )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    @ViewBuilder
    private var contactButton: some View {
        if profile.contactLinks.isEmpty {
            EmptyView()
        } else {
            VStack(spacing: 12) {
                ForEach(profile.contactLinks) { link in
                    Link(destination: link.url) {
                        HStack {
                            Image(systemName: link.iconName)
                            Text(link.title)
                        }
                        .font(ProfileTypography.button)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(link.tintColor)
                        )
                        .scaleEffect(pulse ? 1 : 0.97)
                        .animation(
                            .easeInOut(duration: 1.2)
                                .repeatForever(autoreverses: true),
                            value: pulse
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 8)
        }
    }
    
    private var glassBackground: some View {
        RoundedRectangle(cornerRadius: 28)
            .fill(Color.white.opacity(0.2))
            .background(
                BlurView(style: .systemUltraThinMaterialLight)
                    .clipShape(RoundedRectangle(cornerRadius: 28))
            )
    }
}

struct Skill: View {
    let text: String
    var body: some View {
        Text(text)
            .font(ProfileTypography.skill)
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .background(
                Capsule()
                    .fill(ProfileColors.skillBackground)
            )
            .foregroundColor(ProfileColors.primaryText)
    }
}

struct BlurView: UIViewRepresentable {
    let style: UIBlurEffect.Style
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let red = Double((hex & 0xFF0000) >> 16) / 255.0
        let green = Double((hex & 0x00FF00) >> 8) / 255.0
        let blue = Double(hex & 0x0000FF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        var width: CGFloat = 0
        var height: CGFloat = 0
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        let maxWidth = proposal.width ?? .infinity
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if maxWidth != .infinity, rowWidth > 0, rowWidth + spacing + size.width > maxWidth {
                width = max(width, rowWidth)
                height += rowHeight + lineSpacing
                rowWidth = size.width
                rowHeight = size.height
            } else {
                if rowWidth > 0 {
                    rowWidth += spacing
                }
                rowWidth += size.width
                rowHeight = max(rowHeight, size.height)
            }
        }
        
        width = max(width, rowWidth)
        height += rowHeight
        return CGSize(width: proposal.width ?? width, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        typealias Row = (items: [(index: Int, size: CGSize)], width: CGFloat, height: CGFloat)
        var rows: [Row] = []
        var currentItems: [(index: Int, size: CGSize)] = []
        var currentRowWidth: CGFloat = 0
        var currentRowHeight: CGFloat = 0
        
        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)
            let tentativeWidth = currentItems.isEmpty ? size.width : currentRowWidth + spacing + size.width
            
            if !currentItems.isEmpty, tentativeWidth > bounds.width {
                rows.append((currentItems, currentRowWidth, currentRowHeight))
                currentItems = [(index, size)]
                currentRowWidth = size.width
                currentRowHeight = size.height
            } else {
                currentItems.append((index, size))
                currentRowWidth = tentativeWidth
                currentRowHeight = max(currentRowHeight, size.height)
            }
        }
        
        if !currentItems.isEmpty {
            rows.append((currentItems, currentRowWidth, currentRowHeight))
        }
        
        var y = bounds.minY
        
        for row in rows {
            let rowStartX = bounds.minX + max((bounds.width - row.width) / 2, 0)
            var x = rowStartX
            
            for item in row.items {
                subviews[item.index].place(
                    at: CGPoint(x: x, y: y),
                    proposal: ProposedViewSize(width: item.size.width, height: item.size.height)
                )
                
                x += item.size.width + spacing
            }
            
            y += row.height + lineSpacing
        }
    }
}
#Preview {
    ContentView()
}
