import Foundation
import HomeUI
import ProductsServiceInterface
import ProductsUI
import ProductsUIComponents
import RecentPurchasesServiceInterface
import RootNavigation
import SettingsUI
import SuggestionsServiceInterface
import SwiftUI

struct RootView: View {
    @State private var viewModel: RootViewModel
    private let imageLoader: ProductImageLoader
    
    @SceneStorage("root.selectedTab") private var storedTab = AppTab.home.rawValue
    @AppStorage("profile.displayName") private var storedDisplayName = ""
    
    init(
        productsService: any ProductsService,
        recentPurchasesService: any RecentPurchasesService,
        suggestionsService: any SuggestionsService,
        imageSession: URLSession
    ) {
        imageLoader = ProductImageLoader(session: imageSession)
        _viewModel = State(initialValue: RootViewModel(
            productsService: productsService,
            recentPurchasesService: recentPurchasesService,
            suggestionsService: suggestionsService
        ))
    }
    
    var body: some View {
        @Bindable var viewModel = viewModel
        TabView(selection: $viewModel.selectedTab) {
            Tab(AppTab.home.title, systemImage: AppTab.home.systemImage, value: AppTab.home) {
                HomeView(viewModel: viewModel.home) { product in
                    ProductDetailView(product: product)
                }
            }
            Tab(AppTab.products.title, systemImage: AppTab.products.systemImage, value: AppTab.products) {
                ProductsView(viewModel: viewModel.products)
            }
            Tab(AppTab.settings.title, systemImage: AppTab.settings.systemImage, value: AppTab.settings) {
                SettingsView(viewModel: viewModel.settings)
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .environment(\.productImageLoader, imageLoader)
        .focusedSceneValue(\.rootViewModel, viewModel)
        .onAppear {
            viewModel.restoreTab(from: storedTab)
            viewModel.settings.profile.displayName = storedDisplayName
        }
        .onChange(of: viewModel.selectedTab) {
            storedTab = viewModel.selectedTab.rawValue
        }
        .onChange(of: viewModel.settings.profile.displayName) {
            storedDisplayName = viewModel.settings.profile.displayName
        }
        .onChange(of: storedDisplayName) {
            viewModel.settings.profile.displayName = storedDisplayName
        }
    }
}
