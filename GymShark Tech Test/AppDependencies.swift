import ProductsServiceInterface

protocol AppDependencies {
    var productsService: any ProductsService { get }
}
