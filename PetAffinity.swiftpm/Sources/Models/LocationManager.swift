import Foundation
import CoreLocation

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    @Published var locationName: String = ""
    @Published var isLocating: Bool = false
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var errorMessage: String? = nil

    /// 最后一次成功获取的坐标（用于重试 geocoding）
    private var lastLocation: CLLocation? = nil
    /// 当前重试次数
    private var retryCount: Int = 0
    private let maxRetry = 3

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        authorizationStatus = manager.authorizationStatus
    }

    // MARK: - Public API

    func requestLocation() {
        errorMessage = nil
        retryCount = 0
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            errorMessage = "请在 设置 > 隐私 > 位置服务 中允许本应用访问位置。"
        case .authorizedAlways, .authorizedWhenInUse:
            startLocating()
        @unknown default:
            break
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager,
                         didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            startLocating()
        }
    }

    func locationManager(_ manager: CLLocationManager,
                         didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        lastLocation = location
        reverseGeocode(location: location)
    }

    func locationManager(_ manager: CLLocationManager,
                         didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.isLocating = false
            let code = (error as NSError).code
            if code == CLError.locationUnknown.rawValue {
                // locationUnknown 是暂时性错误，稍等后重试
                self.scheduleRetryLocating()
            } else {
                self.errorMessage = "定位失败，请检查是否开启 GPS 或稍后重试。"
            }
        }
    }

    // MARK: - Private helpers

    private func startLocating() {
        isLocating = true
        errorMessage = nil
        manager.requestLocation()
    }

    /// GPS 暂时不可用时延迟重试
    private func scheduleRetryLocating() {
        guard retryCount < maxRetry else {
            isLocating = false
            errorMessage = "定位超时，请在网络良好的环境下重试。"
            return
        }
        retryCount += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.manager.requestLocation()
        }
    }

    // MARK: - Reverse Geocoding

    private func reverseGeocode(location: CLLocation, attempt: Int = 1) {
        // 避免并发调用 CLGeocoder
        if geocoder.isGeocoding { geocoder.cancelGeocode() }

        geocoder.reverseGeocodeLocation(
            location,
            preferredLocale: Locale(identifier: "zh-Hans")
        ) { [weak self] placemarks, error in
            guard let self else { return }
            DispatchQueue.main.async {
                if let error = error {
                    let nsErr = error as NSError
                    // 网络限流（kCLErrorGeocodeFoundNoResult / kCLErrorNetwork）时重试
                    let retryable = (nsErr.domain == kCLErrorDomain &&
                                    (nsErr.code == CLError.geocodeFoundNoResult.rawValue ||
                                     nsErr.code == CLError.network.rawValue))
                    if retryable && attempt <= self.maxRetry {
                        // 指数退避
                        let delay = Double(attempt) * 1.0
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                            self.reverseGeocode(location: location, attempt: attempt + 1)
                        }
                        return
                    }
                    // 所有重试均失败 → 降级：直接填入经纬度
                    self.isLocating = false
                    let lat = String(format: "%.4f", location.coordinate.latitude)
                    let lon = String(format: "%.4f", location.coordinate.longitude)
                    self.locationName = "\(lat), \(lon)"
                    self.errorMessage = "地址解析失败，已填入坐标，可手动修改。"
                    return
                }

                self.isLocating = false
                self.errorMessage = nil

                guard let placemark = placemarks?.first else {
                    // 解析结果为空 → 同样降级到坐标
                    let lat = String(format: "%.4f", location.coordinate.latitude)
                    let lon = String(format: "%.4f", location.coordinate.longitude)
                    self.locationName = "\(lat), \(lon)"
                    return
                }

                // 优先级：精确地名 > 街道 > 子区域 > 区 > 城市 > 省
                let name = placemark.name
                    ?? placemark.thoroughfare
                    ?? placemark.subLocality
                    ?? placemark.locality
                    ?? placemark.administrativeArea
                    ?? "未知位置"
                self.locationName = name
            }
        }
    }
}
