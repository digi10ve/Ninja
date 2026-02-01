import SwiftUI

struct InfoView: View {
    @Binding var isPresented: Bool
    @AppStorage("appearanceMode") private var appearanceMode: AppearanceMode = .automatic
    
    var body: some View {
        VStack(spacing: 0) {
            // Window Title Bar
            HStack {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.white)
                Text("SYSTEM INFO")
                    .font(.custom("Helvetica Neue", size: 12))
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                Spacer()
                Button(action: { isPresented = false }) {
                    Text("✕")
                        .font(.custom("Helvetica Neue", size: 14))
                        .fontWeight(.medium)
                        .foregroundColor(RetroTheme.text)
                        .frame(width: 18, height: 18)
                        .background(RetroTheme.panel)
                        .border(RetroTheme.border, width: 1)
                }
            }
            .padding(8)
            .frame(width: 340)
            .background(Color.blue)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Branding
                        VStack(spacing: 8) {
                            Text("NINJA")
                                .font(.custom("Helvetica Neue", size: 48))
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                                .italic()
                            
                            Text("Aesthetic Photo Lab")
                                .font(.custom("Helvetica Neue", size: 16))
                                .fontWeight(.light)
                                .foregroundColor(RetroTheme.text)
                                .italic()
                        }
                        .padding(.top, 30)
                        
                        // Specs Table
                        HtmlTableContainer(style: .inset, borderWidth: 1) {
                            VStack(alignment: .leading, spacing: 10) {
                                InfoRow(label: "VERSION", value: AppConfig.currentVersion)
                                InfoRow(label: "BUILD", value: AppConfig.buildNumber)
                                InfoRow(label: "PLATFORM", value: "iOS 16.0+")
                                InfoRow(label: "ENGINE", value: "Metal/CoreImage")
                                InfoRow(label: "SOURCE", value: "[ GITHUB ]", url: "https://github.com/digi10ve/Ninja")
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 16)
                        
                        // Appearance Selector
                        VStack(spacing: 8) {
                            Text("COLOR SCHEME")
                                .font(.custom("Helvetica Neue", size: 10))
                                .fontWeight(.medium)
                                .tracking(1.0)
                                .foregroundColor(RetroTheme.text.opacity(0.6))
                            
                            HtmlTableContainer(style: .outset, borderWidth: 1) {
                                HStack(spacing: 4) {
                                    ForEach(AppearanceMode.allCases, id: \.self) { mode in
                                        Button(action: { appearanceMode = mode }) {
                                            Text(mode.rawValue)
                                                .font(.custom("Helvetica Neue", size: 10))
                                                .fontWeight(.medium)
                                                .foregroundColor(appearanceMode == mode ? .white : RetroTheme.text)
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 8)
                                                .background(appearanceMode == mode ? Color.blue : Color.clear)
                                                .overlay(
                                                    Rectangle()
                                                        .stroke(RetroTheme.border, lineWidth: 1)
                                                )
                                        }
                                    }
                                }
                                .padding(4)
                            }
                        }
                        .padding(.horizontal, 16)
                        
                        // User Actions
                        VStack(spacing: 12) {
                            RetroButton(title: "REPORT BUG") {
                                if let url = URL(string: 
                                    "https://apps.apple.com/app/idYOUR_APP_ID?action=write-review"
                                ) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            
                            RetroButton(title: "SUPPORT DEV") {
                                if let url = URL(string: "https://buymeacoffee.com/digi10ve") {
                                    UIApplication.shared.open(url)
                                }
                            }
                            
                            RetroButton(title: "PRIVACY") {
                                if let url = URL(string: 
                                    "https://www.privacypolicies.com/live/fbe42be0-cc51-49c9-90e2-b0ccee6b19cd"
                                ) {
                                    UIApplication.shared.open(url)
                                }
                            }
                        }
                        .padding(.horizontal, 30)
                        
                        VStack(spacing: 4) {
                            Text("© 2026 digi10ve")
                            Text("Developed with 10ve")
                        }
                        .font(.custom("Helvetica Neue", size: 10))
                        .fontWeight(.light)
                        .foregroundColor(.gray)
                        .padding(.bottom, 30)
                    }
                }
            }
            .background(RetroTheme.background)
            .border(Color.white.opacity(0.5), width: 1)
            .border(RetroTheme.border, width: 2)
            .shadow(color: Color.black.opacity(0.15), radius: 8, x: 4, y: 4)
            .frame(width: 340, height: 640)
            .clipShape(Rectangle())
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    var url: String?
    
    var body: some View {
        HStack {
            Text(label + ":")
                .font(.custom("Helvetica Neue", size: 12))
                .fontWeight(.semibold)
                .foregroundColor(RetroTheme.text)
                .frame(width: 80, alignment: .leading)
            
            if let target = url, let urlObj = URL(string: target) {
                Button(action: { UIApplication.shared.open(urlObj) }) {
                    Text(value)
                        .font(.custom("Helvetica Neue", size: 12))
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                        .underline()
                }
            } else {
                Text(value)
                    .font(.custom("Helvetica Neue", size: 12))
                    .fontWeight(.medium)
                    .foregroundColor(RetroTheme.text)
            }
            Spacer()
        }
    }
}

struct InfoView_Previews: PreviewProvider {
    static var previews: some View {
        InfoView(isPresented: .constant(true))
    }
}
