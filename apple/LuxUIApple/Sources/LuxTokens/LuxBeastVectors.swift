// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import CoreGraphics

/// Official 7 Sovereign Suite spirit beasts.
public enum LuxBeastKind: String, CaseIterable, Codable, Sendable, Identifiable {
    case ori
    case emo
    case flx
    case mgo
    case sen
    case jvs
    case neo

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .ori: return "ori · 白鹿"
        case .emo: return "emo · 锦鲤"
        case .flx: return "flx · 游鲲"
        case .mgo: return "mgo · 灵狐"
        case .sen: return "sen · 雪鸮"
        case .jvs: return "jvs · 白泽"
        case .neo: return "neo · 玉蝉"
        }
    }

    public var clickMotionDuration: Double {
        switch self {
        case .ori: return 0.40
        case .emo: return 0.38
        case .flx: return 0.42
        case .mgo: return 0.36
        case .sen: return 0.36
        case .jvs: return 0.38
        case .neo: return 0.38
        }
    }
}

/// A single official SVG layer in the `512x512` viewBox.
public struct LuxVectorLayer: Equatable, Sendable {
    public enum Role: String, Sendable {
        case primary
        case secondaryAccent
    }

    public let role: Role
    public let pathData: String
    public let fillOpacity: Double
    public let pivot: CGPoint

    public init(role: Role, pathData: String, fillOpacity: Double, pivot: CGPoint) {
        self.role = role
        self.pathData = pathData
        self.fillOpacity = fillOpacity
        self.pivot = pivot
    }
}

/// Keyframe transform sample at normalized time `t` in `[0, 1]`.
public struct LuxLayerKeyframe: Equatable, Sendable {
    public let time: Double
    public let rotationDegrees: Double
    public let translateX: CGFloat
    public let translateY: CGFloat
    public let scaleX: CGFloat
    public let scaleY: CGFloat

    public init(
        time: Double,
        rotationDegrees: Double = 0,
        translateX: CGFloat = 0,
        translateY: CGFloat = 0,
        scaleX: CGFloat = 1,
        scaleY: CGFloat = 1
    ) {
        self.time = time
        self.rotationDegrees = rotationDegrees
        self.translateX = translateX
        self.translateY = translateY
        self.scaleX = scaleX
        self.scaleY = scaleY
    }
}

/// Complete official vector + micro-motion specification for a Sovereign Suite beast.
public struct LuxBeastVectorSpec: Equatable, Sendable {
    public let kind: LuxBeastKind
    public let viewBoxSize: CGFloat
    public let layers: [LuxVectorLayer]
    public let duration: Double
    public let primaryKeyframes: [LuxLayerKeyframe]
    public let secondaryKeyframes: [LuxLayerKeyframe]
    public let secondaryDelay: Double

    public static func spec(for kind: LuxBeastKind) -> LuxBeastVectorSpec {
        switch kind {
        case .jvs: return jvs
        case .ori: return ori
        case .emo: return emo
        case .flx: return flx
        case .mgo: return mgo
        case .sen: return sen
        case .neo: return neo
        }
    }

    /// Official `jvs` 白泽 B5 (exact 2 paths from `assets/logos/jvs/mark-mono.svg`).
    public static let jvs = LuxBeastVectorSpec(
        kind: .jvs,
        viewBoxSize: 512,
        layers: [
            LuxVectorLayer(
                role: .secondaryAccent,
                pathData: "M202.5 190C194.8 201.4 183.9 211.2 177.7 224.1C160.2 260.2 166.9 302.5 195.3 330.4C220.6 355.1 259.8 366.5 272.7 402.6C275.3 409.3 276.6 416.5 275.8 423.2C266.5 407.8 255.1 396.4 239.1 387.6C218 376.3 193.2 371.6 174.6 355.7C164.3 346.9 159.7 335 154.5 323.1C149.7 331.4 148.4 339.1 148.3 348.4C134.4 331.4 132.8 303 139.3 282.4C142.4 272.6 146.8 263.3 151.9 254C144.5 256.6 139 260.7 133.4 266.2C135.2 230.8 170.5 199.3 202.5 190Z",
                fillOpacity: 0.54,
                pivot: CGPoint(x: 204, y: 262)
            ),
            LuxVectorLayer(
                role: .primary,
                pathData: "M165.9 83.7C171.5 94 176.7 107.5 187 117.3C197.3 126.5 210.8 130.7 224.2 132.2C220.2 121.4 217.8 109 223.7 98.7C228.3 110 231.4 120.4 238.6 127.1C248.9 136.9 263.9 140 274.7 149.8C280.9 155.4 284 163.7 290.2 168.9C301.1 177.1 316.5 181.8 324.8 192.1C329.9 198.8 330.5 207.6 336.1 215.3C344.4 225.6 357.3 233.9 370.2 243.2C373.3 245.5 373.8 249.7 372.3 253.8C368.6 263.3 361.4 272.1 352.1 276.2C344.9 279.3 337.2 278.8 329.9 272.6C321.7 265.4 312.4 260.2 300.5 258.1C280.9 255 263.4 261.7 260.3 277.2C257.2 295.8 283 309.2 298 326.2C316 347.4 319.6 375.8 307.8 401.6C303.8 410 298.7 418.1 291.8 423.8C289 403.8 284 386.3 270.6 370.8C244 340.2 198.6 329.3 185 287.2C179 266.9 181.9 240.6 196.8 217.9C204.8 205.7 215.1 197.8 226.2 190C216.1 181.8 208.9 172.7 207.1 159.6C221.1 161.6 240.2 165.5 260.1 177.1C258 165.8 250.5 159.3 240.5 154.4C229.5 149.3 216.4 147.2 204.6 142.8C186 135.8 170.5 124 165.1 105.4C162.9 97.1 163.1 89.1 165.9 83.7ZM280.4 199.5C291.2 197.2 306.2 201.2 317.6 213.8C308.3 215.8 296.9 215 289.7 211.2C285.1 208.6 282.2 203.9 280.4 199.5Z",
                fillOpacity: 1.0,
                pivot: CGPoint(x: 242, y: 278)
            ),
        ],
        duration: 0.38,
        primaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.34, rotationDegrees: -4.0, translateY: -4.0),
            LuxLayerKeyframe(time: 0.68, rotationDegrees: 1.0, translateY: 0.5),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.36, rotationDegrees: 6.5, scaleX: 1.025, scaleY: 1.025),
            LuxLayerKeyframe(time: 0.72, rotationDegrees: -1.2),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryDelay: 0.030
    )

    /// Official `ori` 白鹿 (`assets/logos/ori/mark-mono.svg`).
    public static let ori = LuxBeastVectorSpec(
        kind: .ori,
        viewBoxSize: 512,
        layers: [
            LuxVectorLayer(
                role: .secondaryAccent,
                pathData: "M240 324C247 327 255 333 261 335C267 337 272 335 275 336C279 338 280 342 282 345C282 354 279 364 281 373C282 383 290 392 294 400L285 409C277 405 269 401 262 395C255 389 249 383 244 373C238 363 233 348 227 337L240 324Z",
                fillOpacity: 0.54,
                pivot: CGPoint(x: 230, y: 320)
            ),
            LuxVectorLayer(
                role: .primary,
                pathData: "M125 87L140 88C141 99 141 113 143 122C144 132 147 137 150 144C154 152 158 161 164 167C169 174 177 179 184 185C182 173 177 162 177 151C177 141 182 132 184 121L196 128C195 138 192 150 193 159C194 169 198 179 204 186C209 194 218 201 226 205C236 210 248 212 258 212C268 212 278 210 287 206C296 202 304 195 310 187C316 179 321 166 322 156C323 147 320 137 318 128L332 122C334 132 338 141 338 151C338 162 334 174 332 185C339 179 347 172 352 164C358 157 362 149 366 142C369 134 371 126 373 117C374 108 374 97 375 88L389 88C389 98 389 111 388 119C387 128 384 134 382 140C380 147 377 154 373 160C370 167 365 173 359 181C354 187 348 193 341 199C334 204 322 210 314 214C306 218 301 221 292 223C282 225 270 226 261 226C251 228 243 226 235 225C227 224 220 222 212 219C204 216 195 212 186 206C176 201 166 193 159 186C152 179 147 170 142 163C138 155 134 148 132 140C128 133 126 126 125 117C124 109 125 99 124 91L125 87ZM149 225C162 226 176 224 189 228C201 232 212 241 223 247C235 246 248 244 258 244C268 244 275 243 286 247C304 256 345 283 372 300C369 307 365 317 362 322C359 327 358 331 353 332C345 334 325 331 313 333C302 334 290 340 281 341C276 342 273 342 268 341C263 340 256 339 250 336C245 333 240 326 235 321C235 331 235 340 237 349C240 357 244 366 250 374C256 383 264 391 274 399C284 406 298 412 310 418L161 418C161 410 159 403 160 393C161 380 164 360 168 346C172 332 178 318 185 306C190 294 198 284 205 273C198 271 189 270 183 267C176 265 171 262 167 259C163 255 160 251 157 246C154 241 152 234 149 229L149 225Z",
                fillOpacity: 1.0,
                pivot: CGPoint(x: 256, y: 226)
            ),
        ],
        duration: 0.40,
        primaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.34, rotationDegrees: 4.5, translateY: 3.0),
            LuxLayerKeyframe(time: 0.68, rotationDegrees: -1.4),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.30, rotationDegrees: -2.5, translateY: -4.0, scaleX: 1.03, scaleY: 1.03),
            LuxLayerKeyframe(time: 0.68, rotationDegrees: 0.8),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryDelay: 0.0
    )

    /// Official `emo` 锦鲤 (`assets/logos/emo/mark-mono.svg`).
    public static let emo = LuxBeastVectorSpec(
        kind: .emo,
        viewBoxSize: 512,
        layers: [
            LuxVectorLayer(
                role: .secondaryAccent,
                pathData: "M269.7 226.1C281.9 218.7 294 211.9 305.7 205.8C312.1 233.7 297.6 262.6 273.2 275.8C276.6 258.6 275 241.8 269.7 226.1ZM209.8 335.2C227.6 358 253.9 369.2 282.4 371.2C309.4 373.2 329.1 390.5 336.2 423C318.9 409.3 297.6 408.8 274.2 404.2C242.8 398 218.4 374.3 209.8 335.2Z",
                fillOpacity: 0.54,
                pivot: CGPoint(x: 208, y: 336)
            ),
            LuxVectorLayer(
                role: .primary,
                pathData: "M319.9 182.4C308.8 176.4 302.7 166.2 300.1 153.5C296.6 167.2 300.6 179.9 308.2 190.6C292.5 201.7 274.2 210.4 257 222C227.7 241.8 203.2 267.2 198.1 299.2C194.8 320 198.8 341.8 208.3 361.6C189.5 348.4 176.3 326.6 168.7 303.7C147.4 239.8 168.7 171.3 222.5 129.7C249.4 108.9 279.3 96.2 311.8 92.6C332.9 90.3 349.4 93.1 357.5 101.2C365.6 109.4 365.9 121.5 360 134.7C352.1 152.5 337.7 170.8 319.9 182.4ZM182.9 263.6C178.8 235.7 188 202.2 208.3 176.9C225.5 155.3 246.8 142.9 270.7 141.3C250.9 150.5 232.1 166.2 216.9 187.5C202.2 208.1 190.5 235.7 182.9 263.6ZM230.6 110.9C209.3 124.6 190.5 140.8 175.8 160.1C169.2 149.5 161.6 141.8 151.9 136.8C173.8 115.5 203.2 107.3 230.6 110.9ZM206.2 300.2C215.4 321.5 236.7 332.7 262.6 328.1C294.9 322.4 335.1 307.3 367.6 329.6C344.3 334.7 321.9 354.5 294 359.8C253.5 367.4 209.3 343.3 206.2 300.2Z",
                fillOpacity: 1.0,
                pivot: CGPoint(x: 256, y: 232)
            ),
        ],
        duration: 0.38,
        primaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.34, rotationDegrees: -3.5, translateX: 4.0, translateY: -4.0),
            LuxLayerKeyframe(time: 0.68, rotationDegrees: 1.0),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.38, rotationDegrees: 10.0),
            LuxLayerKeyframe(time: 0.72, rotationDegrees: -2.0),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryDelay: 0.035
    )

    /// Official `flx` 游鲲 (`assets/logos/flx/mark-mono.svg`).
    public static let flx = LuxBeastVectorSpec(
        kind: .flx,
        viewBoxSize: 512,
        layers: [
            LuxVectorLayer(
                role: .secondaryAccent,
                pathData: "M343 122C346 125 351 126 355 131C359 135 365 141 367 150C372 164 375 192 378 212C375 216 374 221 368 222C360 224 337 224 327 224C320 224 317 224 310 220C304 217 295 208 287 202C300 191 316 181 325 168C335 154 337 136 343 122Z",
                fillOpacity: 0.54,
                pivot: CGPoint(x: 344, y: 214)
            ),
            LuxVectorLayer(
                role: .primary,
                pathData: "M414 247C402 260 393 276 378 288C362 301 340 315 323 323C306 332 293 335 274 339C255 343 233 340 209 349C186 357 150 380 131 389C118 395 107 397 97 399C88 401 82 401 73 402C87 397 101 394 114 388C128 380 145 370 156 361C167 353 172 346 179 336C185 326 189 314 191 302C194 290 194 281 191 268C189 256 183 239 175 226C168 213 159 202 147 191C135 182 120 173 107 166C113 164 120 161 128 160C136 159 147 159 159 160C171 161 189 164 202 168C214 173 224 178 238 186C255 198 290 226 308 238C322 246 334 250 345 254C358 257 371 258 382 257C394 256 403 250 414 247ZM306 215C316 216 323 219 335 219C346 219 366 216 377 217C386 218 393 225 399 226C403 228 408 228 412 228C404 232 399 238 390 239C380 241 366 241 356 240C346 238 339 235 332 230C323 227 314 221 306 216L306 215Z",
                fillOpacity: 1.0,
                pivot: CGPoint(x: 256, y: 268)
            ),
        ],
        duration: 0.42,
        primaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.38, rotationDegrees: -3.5, translateX: 12.0, translateY: -8.0, scaleX: 1.028, scaleY: 1.028),
            LuxLayerKeyframe(time: 0.72, rotationDegrees: 0.8),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.34, rotationDegrees: 11.0),
            LuxLayerKeyframe(time: 0.72, rotationDegrees: -1.5),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryDelay: 0.0
    )

    /// Official `mgo` 灵狐 (`assets/logos/mgo/mark-mono.svg`).
    public static let mgo = LuxBeastVectorSpec(
        kind: .mgo,
        viewBoxSize: 512,
        layers: [
            LuxVectorLayer(
                role: .secondaryAccent,
                pathData: "M137.7 106.2C125.7 148.7 125.7 198.6 139.6 241.1L190.4 194.9ZM374.3 106.2C386.3 148.7 386.3 198.6 372.4 241.1L321.6 194.9ZM139.6 241.1L113.7 298.4L214.4 364.9C217.2 361.2 217.2 355.6 215.3 348.2C208 315 185.8 276.2 147 244.8ZM372.4 241.1L398.3 298.4L297.6 364.9C294.8 361.2 294.8 355.6 296.7 348.2C304 315 326.2 276.2 365 244.8Z",
                fillOpacity: 0.54,
                pivot: CGPoint(x: 256, y: 182)
            ),
            LuxVectorLayer(
                role: .primary,
                pathData: "M137.7 106.2L219 176.4H293L374.3 106.2L321.6 194.9L372.4 241.1C328.1 261.4 296.7 287.3 284.6 327.9C280 344.6 278.2 366.7 277.3 390.8L256 404.6L234.7 390.8C233.8 366.7 232 344.6 227.4 327.9C215.3 287.3 183.9 261.4 139.6 241.1L190.4 194.9Z",
                fillOpacity: 1.0,
                pivot: CGPoint(x: 256, y: 280)
            ),
        ],
        duration: 0.36,
        primaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.38, rotationDegrees: -2.6, translateY: -4.0),
            LuxLayerKeyframe(time: 0.72, rotationDegrees: 0.8),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.30, rotationDegrees: -6.0, translateY: -4.0),
            LuxLayerKeyframe(time: 0.68, rotationDegrees: 1.5),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryDelay: 0.025
    )

    /// Official `sen` 雪鸮 (`assets/logos/sen/mark-mono.svg`).
    public static let sen = LuxBeastVectorSpec(
        kind: .sen,
        viewBoxSize: 512,
        layers: [
            LuxVectorLayer(
                role: .primary,
                pathData: "M156 101C162 105 167 111 174 114C182 118 189 122 199 121C207 120 222 111 232 109C241 106 248 106 256 106C264 106 271 107 280 109C291 111 307 120 316 121C326 122 333 117 339 113C346 110 351 105 356 101C356 106 357 111 355 117C353 123 348 130 345 133C341 137 337 139 331 142C323 146 307 152 298 157C288 163 282 169 277 174C273 180 271 183 268 190L256 223C252 212 248 199 244 190C241 183 238 179 234 173C229 167 223 162 214 157C205 152 189 146 181 142C176 140 172 138 168 134C166 131 161 126 158 121C156 115 156 109 154 104L156 101ZM167 154L178 159L172 180C170 186 171 190 171 195C172 200 173 204 175 209C177 214 179 219 183 224C187 228 192 233 199 237C207 241 228 248 238 253C245 257 250 261 256 265C262 261 267 257 274 253C284 248 305 241 313 237C320 233 325 228 329 224C333 219 335 214 337 209C339 204 340 200 341 195C341 190 342 186 340 180L334 159L345 154C346 157 348 159 349 163C351 167 353 173 354 180C355 188 355 199 354 207C353 215 348 221 349 230C349 239 357 249 359 258C361 268 362 278 362 287C361 296 359 305 356 312C354 319 352 325 348 332C346 338 341 346 336 351L319 372C314 364 309 356 307 347C304 339 303 330 303 320C303 311 304 304 307 294C309 283 314 272 319 261C312 269 304 276 298 286C293 295 289 308 287 315C285 323 285 329 285 336C285 342 285 347 287 353L299 389L276 405C269 409 263 415 256 415C249 415 243 409 236 405L213 389L225 353C227 347 227 342 227 336C227 329 227 323 225 315C223 308 219 295 214 286C208 276 200 269 193 261C198 272 203 283 205 294C208 304 209 311 209 320C209 330 208 339 205 347C203 356 198 364 193 372L176 351C171 346 166 338 164 332C160 325 158 319 156 312C153 305 151 298 151 289C150 280 151 268 153 258C155 248 163 239 163 230C164 222 159 216 158 209C157 203 156 198 157 190C159 181 163 167 166 155L167 154ZM203 171C206 173 209 173 213 176L229 193C226 195 224 200 220 201C216 202 209 201 206 199C202 196 200 192 200 187C199 183 202 177 203 171ZM309 171C310 177 313 183 312 187C312 192 310 196 306 199C303 201 296 202 292 201C288 200 286 195 283 193L299 176C303 173 306 173 309 171Z",
                fillOpacity: 1.0,
                pivot: CGPoint(x: 256, y: 186)
            ),
        ],
        duration: 0.36,
        primaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.30, translateY: 3.0, scaleY: 0.96),
            LuxLayerKeyframe(time: 0.70, scaleY: 1.02),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryKeyframes: [LuxLayerKeyframe(time: 0.0), LuxLayerKeyframe(time: 1.0)],
        secondaryDelay: 0.0
    )

    /// Official `neo` 汉八刀玉蝉 (`assets/logos/neo/mark-mono.svg`).
    public static let neo = LuxBeastVectorSpec(
        kind: .neo,
        viewBoxSize: 512,
        layers: [
            LuxVectorLayer(
                role: .secondaryAccent,
                pathData: "M256 204Q271 222.5 284.5 242.5Q272 311.5 256 380Q240 311.5 227.5 242.5Q241 222.5 256 204Z",
                fillOpacity: 0.54,
                pivot: CGPoint(x: 256, y: 282)
            ),
            LuxVectorLayer(
                role: .primary,
                pathData: "M256 97Q292 115.5 325 136.5Q292 157.5 256 176Q220 157.5 187 136.5Q220 115.5 256 97Z M184 156Q215 172 244.5 190Q226.5 213.5 209.5 239.5Q224.5 327 244.5 414.5Q193.5 358 147 297.5Q164 226 184 156Z M328 156Q297 172 267.5 190Q285.5 213.5 302.5 239.5Q287.5 327 267.5 414.5Q318.5 358 365 297.5Q348 226 328 156Z",
                fillOpacity: 1.0,
                pivot: CGPoint(x: 256, y: 174)
            ),
        ],
        duration: 0.38,
        primaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.32, translateY: -3.0, scaleX: 1.035, scaleY: 1.0),
            LuxLayerKeyframe(time: 0.68, scaleX: 0.995, scaleY: 1.0),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryKeyframes: [
            LuxLayerKeyframe(time: 0.00),
            LuxLayerKeyframe(time: 0.36, translateY: -3.0, scaleX: 1.045, scaleY: 1.045),
            LuxLayerKeyframe(time: 0.72, scaleX: 1.0, scaleY: 1.0),
            LuxLayerKeyframe(time: 1.00),
        ],
        secondaryDelay: 0.025
    )
}
