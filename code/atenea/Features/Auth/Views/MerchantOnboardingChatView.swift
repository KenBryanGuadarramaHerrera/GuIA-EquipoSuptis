import SwiftUI

struct MerchantOnboardingChatView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var languageManager: LanguageManager
    @ObservedObject var userManager = UserManager.shared
    @Binding var isLoggedIn: Bool
    let userInfo: UserRegistrationInfo

    @State private var messages: [OnboardingMessage] = []
    @State private var inputText = ""
    @State private var isTyping = false
    @State private var extractedData = ExtractedBusinessData()
    @State private var showLocationMap = false
    @State private var businessLocation: BusinessLocation?
    @State private var routeWaypoints: [RouteWaypoint]?
    @State private var showAddProducts = false
    @State private var pendingMerchant: Merchant?
    @State private var isRegistering = false
    @State private var errorMessage: String?
    @State private var showRadar = false
    @FocusState private var isInputFocused: Bool

    private let service = SecretarIAService.shared

    var body: some View {
        ZStack {
            backgroundGradient
            VStack(spacing: 0) {
                headerBar
                progressChipsBar
                messagesScrollView
                if extractedData.isComplete {
                    ctaSection
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                inputBar
            }
        }
        .navigationBarHidden(true)
        .task { await startConversation() }
        .onChange(of: extractedData.isComplete) { complete in
            if complete { showRadar = true }
        }
        .sheet(isPresented: $showRadar) {
            BusinessRadarView(businessData: extractedData) {
                showRadar = false
                showLocationMap = true
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showLocationMap) {
            NavigationStack {
                BusinessLocationMapView(
                    selectedLocation: $businessLocation,
                    isMobileBusinesse: extractedData.mobility == .mobile,
                    routeWaypoints: $routeWaypoints
                )
            }
        }
        .fullScreenCover(isPresented: $showAddProducts) {
            if let merchant = pendingMerchant {
                AddProductsView(
                    onSave: { products in
                        finalizeMerchantProducts(merchant: merchant, products: products)
                    },
                    merchantId: merchant.id.uuidString
                )
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [Color.sedecoInk, Color.sedecoInk.opacity(0.85)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack(spacing: 14) {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color.white.opacity(0.12)))
            }

            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.sedecoGold, Color.sedecoRed],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 38, height: 38)

                    Text("A")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("ARIA")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 6, height: 6)
                        Text("Asistente de registro")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.65))
                    }
                }
            }

            Spacer()

            Button(action: { showRadar = true }) {
                HStack(spacing: 4) {
                    Text("Saltar")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundStyle(Color.white.opacity(0.45))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    // MARK: - Progress Chips

    private var progressChipsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ProgressChip(label: "Nombre", isCollected: extractedData.businessName != nil)
                ProgressChip(label: "Giro", isCollected: extractedData.businessType != nil)
                ProgressChip(label: "Tipo", isCollected: extractedData.mobility != nil)
                ProgressChip(label: "Tamaño", isCollected: extractedData.businessSize != nil)
                ProgressChip(label: "Descripción", isCollected: extractedData.description != nil)
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 10)
    }

    // MARK: - Messages

    private var messagesScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(messages) { msg in
                        MessageBubble(message: msg)
                            .id(msg.id)
                    }

                    if isTyping {
                        TypingBubble()
                            .id("typing")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .onChange(of: messages.count) { _ in
                scrollToLatest(proxy: proxy)
            }
            .onChange(of: isTyping) { _ in
                scrollToLatest(proxy: proxy)
            }
        }
    }

    private func scrollToLatest(proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.3)) {
            if isTyping {
                proxy.scrollTo("typing", anchor: .bottom)
            } else if let last = messages.last {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }

    // MARK: - CTA Section

    private var ctaSection: some View {
        VStack(spacing: 10) {
            Divider()
                .background(Color.white.opacity(0.1))
                .padding(.bottom, 4)

            if !hasConfiguredLocation {
                Button(action: { showRadar = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: extractedData.mobility == .mobile ? "map.fill" : "mappin.circle.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text(extractedData.mobility == .mobile ? "Configurar Ruta" : "Ubicar Negocio")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(Color.sedecoInk)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [Color.sedecoGold, Color.sedecoGold.opacity(0.85)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.horizontal, 20)
            } else {
                Button(action: { Task { await completeRegistration() } }) {
                    HStack(spacing: 8) {
                        if isRegistering {
                            ProgressView()
                                .scaleEffect(x: 0.8, y: 0.8)
                                .tint(Color.sedecoInk)
                        } else {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Completar Registro")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                        }
                    }
                    .foregroundStyle(Color.sedecoInk)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [Color.sedecoGold, Color.sedecoRed.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .opacity(isRegistering ? 0.7 : 1)
                }
                .padding(.horizontal, 20)
                .disabled(isRegistering)
            }
        }
        .padding(.bottom, 8)
        .background(Color.sedecoInk)
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField("Escribe aquí...", text: $inputText, axis: .vertical)
                .font(.system(size: 15, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1...4)
                .focused($isInputFocused)
                .padding(.horizontal, 16)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(Color.white.opacity(0.15), lineWidth: 1)
                        )
                )
                .submitLabel(.send)
                .onSubmit { Task { await sendUserMessage() } }

            Button(action: { Task { await sendUserMessage() } }) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(
                        inputText.trimmingCharacters(in: .whitespaces).isEmpty
                            ? AnyShapeStyle(Color.white.opacity(0.25))
                            : AnyShapeStyle(
                                LinearGradient(
                                    colors: [Color.sedecoGold, Color.sedecoRed],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
            }
            .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty || isTyping)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(Color.sedecoInk)
        .padding(.bottom, isInputFocused ? 0 : 16)
    }

    // MARK: - Logic

    private var hasConfiguredLocation: Bool {
        if extractedData.mobility == .mobile {
            return routeWaypoints != nil && (routeWaypoints?.count ?? 0) >= 2
        }
        return businessLocation != nil
    }

    private func startConversation() async {
        isTyping = true
        let trigger = OnboardingMessage(role: .user, content: "Hola, quiero registrar mi negocio")
        do {
            let (text, data) = try await service.sendMessage(history: [trigger])
            isTyping = false
            withAnimation {
                // Guardar trigger + respuesta para que el historial sea user→assistant→user→...
                messages.append(trigger)
                messages.append(OnboardingMessage(role: .assistant, content: text))
            }
            if let d = data { withAnimation { extractedData = d } }
        } catch {
            isTyping = false
            withAnimation {
                messages.append(trigger)
                messages.append(OnboardingMessage(
                    role: .assistant,
                    content: "¡Hola! Soy ARIA, tu asistente de registro en Atenea. ¿Cómo se llama tu negocio?"
                ))
            }
        }
    }

    private func sendUserMessage() async {
        let text = inputText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }

        withAnimation { messages.append(OnboardingMessage(role: .user, content: text)) }
        inputText = ""
        isTyping = true

        do {
            let (reply, data) = try await service.sendMessage(history: messages)
            isTyping = false
            withAnimation {
                messages.append(OnboardingMessage(role: .assistant, content: reply))
                if let d = data { extractedData = d }
            }
        } catch {
            isTyping = false
            withAnimation {
                messages.append(OnboardingMessage(role: .assistant, content: "Disculpa, hubo un problema. ¿Puedes repetirlo?"))
            }
        }
    }

    private func completeRegistration() async {
        isRegistering = true

        let newUser = User(
            email: userInfo.email,
            name: userInfo.fullName,
            role: .merchant,
            accessibilityOption: userInfo.accessibilityOption,
            age: userInfo.age,
            country: userInfo.country,
            phoneNumber: userInfo.phoneNumber
        )

        let businessName = extractedData.businessName ?? userInfo.fullName
        let businessType = extractedData.businessType ?? .other
        let isMobile = extractedData.mobility == .mobile

        if isMobile, let waypoints = routeWaypoints {
            MapboxRoutingService.shared.calculateRoute(waypoints: waypoints, profile: .walking) { result in
                DispatchQueue.main.async {
                    let route: MerchantRoute
                    switch result {
                    case .success(let response) where response.routes.first != nil:
                        let r = response.routes.first!
                        route = MerchantRoute(merchantId: newUser.id, waypoints: waypoints, estimatedDuration: r.duration, estimatedDistance: r.distance, isActive: true)
                    default:
                        route = MerchantRoute(merchantId: newUser.id, waypoints: waypoints, isActive: true)
                    }
                    finalize(user: newUser, businessName: businessName, businessType: businessType, isStatic: false, route: route)
                }
            }
        } else {
            finalize(user: newUser, businessName: businessName, businessType: businessType, isStatic: !isMobile, route: nil)
        }
    }

    private func finalize(user: User, businessName: String, businessType: BusinessType, isStatic: Bool, route: MerchantRoute?) {
        userManager.currentUser = user
        Task { try? await SupabaseService.shared.saveUser(user) }

        MerchantManager.shared.registerMerchant(
            userId: user.id,
            businessName: businessName,
            businessType: businessType,
            isStatic: isStatic,
            location: businessLocation,
            route: route,
            waypoints: routeWaypoints
        )

        pendingMerchant = MerchantManager.shared.currentMerchantProfile
        isRegistering = false
        showAddProducts = true
    }

    private func finalizeMerchantProducts(merchant: Merchant, products: [Product]) {
        if let index = MerchantManager.shared.merchants.firstIndex(where: { $0.id == merchant.id }) {
            let updated = Merchant(
                id: merchant.id,
                userId: merchant.userId,
                businessName: merchant.businessName,
                category: merchant.category,
                emoji: merchant.emoji,
                description: merchant.description,
                products: products,
                schedule: merchant.schedule,
                isActive: merchant.isActive,
                isStatic: merchant.isStatic,
                currentLocation: merchant.currentLocation,
                route: merchant.route
            )
            MerchantManager.shared.merchants[index] = updated
            MerchantManager.shared.currentMerchantProfile = updated
            Task { _ = try? await SupabaseService.shared.saveMerchant(updated) }
        }
        withAnimation { isLoggedIn = true }
    }
}

// MARK: - Message Bubble

struct MessageBubble: View {
    let message: OnboardingMessage

    var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isUser { Spacer(minLength: 60) }

            if !isUser {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color.sedecoGold, Color.sedecoRed], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 28, height: 28)
                    Text("A")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                }
            }

            Text(message.content)
                .font(.system(size: 15, design: .rounded))
                .foregroundStyle(isUser ? .white : Color.sedecoInk)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Group {
                        if isUser {
                            LinearGradient(colors: [Color.sedecoRed, Color.sedecoRed.opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        } else {
                            Color.white
                        }
                    }
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
                .shadow(color: Color.black.opacity(isUser ? 0.2 : 0.08), radius: 6, x: 0, y: 3)

            if !isUser { Spacer(minLength: 60) }
        }
        .frame(maxWidth: .infinity, alignment: isUser ? .trailing : .leading)
        .transition(.asymmetric(
            insertion: .move(edge: isUser ? .trailing : .leading).combined(with: .opacity),
            removal: .opacity
        ))
    }
}

// MARK: - Typing Bubble

struct TypingBubble: View {
    @State private var animate = false

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Color.sedecoGold, Color.sedecoRed], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 28, height: 28)
                Text("A")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
            }

            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(Color.sedecoInk.opacity(0.4))
                        .frame(width: 8, height: 8)
                        .offset(y: animate ? -5 : 0)
                        .animation(
                            .easeInOut(duration: 0.45)
                                .repeatForever()
                                .delay(Double(i) * 0.15),
                            value: animate
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)

            Spacer(minLength: 60)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear { animate = true }
        .transition(.move(edge: .leading).combined(with: .opacity))
    }
}

// MARK: - Progress Chip

struct ProgressChip: View {
    let label: String
    let isCollected: Bool

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: isCollected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 11, weight: .semibold))
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
        }
        .foregroundStyle(isCollected ? Color.sedecoGold : Color.white.opacity(0.45))
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(isCollected ? Color.sedecoGold.opacity(0.15) : Color.white.opacity(0.07))
                .overlay(
                    Capsule()
                        .stroke(isCollected ? Color.sedecoGold.opacity(0.4) : Color.white.opacity(0.12), lineWidth: 1)
                )
        )
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isCollected)
    }
}
