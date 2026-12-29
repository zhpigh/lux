#include "lux_motion.hpp"

#include <algorithm>
#include <cmath>

namespace lux {

namespace {
constexpr float kMaxSpringDt = 1.0f / 60.0f;

float eval_bezier_axis(float u, float p1, float p2) noexcept {
    const float inv = 1.0f - u;
    return 3.0f * inv * inv * u * p1 + 3.0f * inv * u * u * p2 + u * u * u;
}

float eval_bezier_slope(float u, float p1, float p2) noexcept {
    const float inv = 1.0f - u;
    return 3.0f * inv * inv * p1 + 6.0f * inv * u * (p2 - p1) + 3.0f * u * u * (1.0f - p2);
}

float lerp(float a, float b, float t) noexcept {
    return a + (b - a) * t;
}

struct KeyframeScalar {
    float p;
    float value;
};

template <size_t N>
float sample_piecewise(const std::array<KeyframeScalar, N>& keys, float p, const CubicBezier& curve) noexcept {
    const float clamped = std::clamp(p, 0.0f, 1.0f);
    for (size_t i = 0; i + 1 < N; ++i) {
        if (clamped >= keys[i].p && clamped <= keys[i + 1].p) {
            const float span = keys[i + 1].p - keys[i].p;
            const float local_t = span > 1e-6f ? (clamped - keys[i].p) / span : 1.0f;
            return lerp(keys[i].value, keys[i + 1].value, curve.sample(local_t));
        }
    }
    return keys.back().value;
}
} // namespace

// ---------------------------------------------------------------------------
// CubicBezier
// ---------------------------------------------------------------------------
float CubicBezier::sample(float t) const noexcept {
    const float x = std::clamp(t, 0.0f, 1.0f);
    if (x <= 0.0f || x >= 1.0f) {
        return x;
    }
    float u = x;
    for (int i = 0; i < 6; ++i) {
        const float err = eval_bezier_axis(u, x1, x2) - x;
        const float slope = eval_bezier_slope(u, x1, x2);
        if (std::fabs(slope) < 1e-6f) {
            break;
        }
        u = std::clamp(u - err / slope, 0.0f, 1.0f);
    }
    return eval_bezier_axis(u, y1, y2);
}

// ---------------------------------------------------------------------------
// SpringState (stiffness=420, damping=34, mass=0.9)
// ---------------------------------------------------------------------------
SpringState::SpringState(float initial, SpringConfig cfg) noexcept
    : cfg_(cfg), value_(initial), velocity_(0.0f), target_(initial), settled_(true) {}

void SpringState::set_target(float target) noexcept {
    if (std::fabs(target - target_) > cfg_.rest_epsilon) {
        target_ = target;
        settled_ = false;
    }
}

void SpringState::snap(float value) noexcept {
    value_ = value;
    target_ = value;
    velocity_ = 0.0f;
    settled_ = true;
}

float SpringState::step(float dt_sec, bool reduced_motion) noexcept {
    if (settled_ || dt_sec <= 0.0f) {
        return value_;
    }
    if (reduced_motion) {
        snap(target_);
        return value_;
    }

    float remaining = std::min(dt_sec, 0.25f);
    while (remaining > 0.0f && !settled_) {
        const float h = std::min(remaining, kMaxSpringDt);
        const float disp = value_ - target_;
        const float accel = (-cfg_.stiffness * disp - cfg_.damping * velocity_) / cfg_.mass;
        velocity_ += accel * h;
        value_ += velocity_ * h;
        remaining -= h;

        if (std::fabs(value_ - target_) <= cfg_.rest_epsilon && std::fabs(velocity_) <= cfg_.rest_epsilon) {
            snap(target_);
        }
    }
    return value_;
}

// ---------------------------------------------------------------------------
// Sovereign Spirit Click Micro-Motion (360-420ms, exact 512x512 viewBox pivots)
// ---------------------------------------------------------------------------
uint32_t spirit_click_duration_ms(AppBrand brand) noexcept {
    switch (brand) {
        case AppBrand::Ori: return 400U;
        case AppBrand::Emo: return 380U;
        case AppBrand::Flx: return 420U;
        case AppBrand::Mgo: return 360U;
        case AppBrand::MgoMirror: return 380U;
        case AppBrand::Sen: return 360U;
        case AppBrand::Jvs: return 380U;
        case AppBrand::Neo: return 380U;
    }
    return 380U;
}

SpiritClickPose evaluate_spirit_click(
    AppBrand brand,
    uint32_t elapsed_ms,
    bool reduced_motion) noexcept {
    SpiritClickPose pose{};
    const uint32_t dur = spirit_click_duration_ms(brand);
    if (reduced_motion || elapsed_ms == 0U || elapsed_ms >= dur) {
        pose.is_static_rest = true;
        return pose;
    }

    pose.is_static_rest = false;
    const float p = static_cast<float>(elapsed_ms) / static_cast<float>(dur);

    switch (brand) {
        case AppBrand::Jvs: {
            // Baize B5: Layer 1 pivot (242, 278), Layer 2 titanium mane pivot (204, 262) + 30ms delay.
            pose.primary.pivot_x = 242.0f;
            pose.primary.pivot_y = 278.0f;
            pose.primary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.34f, -4.0f}, {0.68f, 1.0f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.primary.translate_y = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.34f, -4.0f}, {0.68f, 0.5f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);

            pose.secondary.pivot_x = 204.0f;
            pose.secondary.pivot_y = 262.0f;
            const float delayed_ms = elapsed_ms > 30U ? static_cast<float>(elapsed_ms - 30U) : 0.0f;
            const float p2 = std::clamp(delayed_ms / static_cast<float>(dur - 30U), 0.0f, 1.0f);
            pose.secondary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.36f, 6.5f}, {0.72f, -1.2f}, {1.0f, 0.0f}}}, p2, curves::kSpiritClick);
            const float s2 = sample_piecewise<4>(
                {{{0.0f, 1.0f}, {0.36f, 1.025f}, {0.72f, 1.0f}, {1.0f, 1.0f}}}, p2, curves::kSpiritClick);
            pose.secondary.scale_x = s2;
            pose.secondary.scale_y = s2;
            break;
        }
        case AppBrand::Ori: {
            pose.primary.pivot_x = 230.0f;
            pose.primary.pivot_y = 320.0f;
            pose.primary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.34f, 5.6f}, {0.68f, -1.4f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.primary.translate_y = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.34f, 4.0f}, {0.68f, -0.5f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.secondary.pivot_x = 256.0f;
            pose.secondary.pivot_y = 226.0f;
            pose.secondary.translate_y = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.30f, -6.0f}, {0.68f, 1.0f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            const float s = sample_piecewise<4>(
                {{{0.0f, 1.0f}, {0.30f, 1.038f}, {0.68f, 1.0f}, {1.0f, 1.0f}}}, p, curves::kSpiritClick);
            pose.secondary.scale_x = s;
            pose.secondary.scale_y = s;
            pose.secondary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.30f, -2.5f}, {0.68f, 0.6f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            break;
        }
        case AppBrand::Emo: {
            pose.primary.pivot_x = 256.0f;
            pose.primary.pivot_y = 232.0f;
            pose.primary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.34f, -3.5f}, {0.68f, 1.0f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.primary.translate_x = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.34f, 4.0f}, {0.68f, -0.8f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.primary.translate_y = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.34f, -4.0f}, {0.68f, 0.8f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.secondary.pivot_x = 208.0f;
            pose.secondary.pivot_y = 336.0f;
            pose.secondary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.38f, 12.0f}, {0.72f, -2.0f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            break;
        }
        case AppBrand::Flx: {
            pose.primary.pivot_x = 256.0f;
            pose.primary.pivot_y = 268.0f;
            pose.primary.translate_x = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.38f, 12.0f}, {0.72f, -2.0f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.primary.translate_y = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.38f, -8.0f}, {0.72f, 1.5f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.primary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.38f, -3.5f}, {0.72f, 0.8f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            const float s = sample_piecewise<4>(
                {{{0.0f, 1.0f}, {0.38f, 1.028f}, {0.72f, 1.0f}, {1.0f, 1.0f}}}, p, curves::kSpiritClick);
            pose.primary.scale_x = s;
            pose.primary.scale_y = s;
            pose.secondary.pivot_x = 344.0f;
            pose.secondary.pivot_y = 214.0f;
            pose.secondary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.34f, 11.0f}, {0.72f, -1.5f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            break;
        }
        case AppBrand::Mgo: {
            pose.primary.pivot_x = 256.0f;
            pose.primary.pivot_y = 280.0f;
            pose.primary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.38f, -2.6f}, {0.72f, 0.6f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.primary.translate_y = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.38f, -4.0f}, {0.72f, 0.6f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.secondary.pivot_x = 196.0f;
            pose.secondary.pivot_y = 182.0f;
            pose.secondary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.26f, -10.0f}, {0.68f, 1.5f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            break;
        }
        case AppBrand::MgoMirror: {
            pose.primary.pivot_x = 256.0f;
            pose.primary.pivot_y = 256.0f;
            const float s = sample_piecewise<4>(
                {{{0.0f, 1.0f}, {0.34f, 1.06f}, {0.68f, 1.01f}, {1.0f, 1.0f}}}, p, curves::kMirrorSnap);
            pose.primary.scale_x = s;
            pose.primary.scale_y = s;
            pose.secondary.translate_x = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.30f, 15.0f}, {0.54f, 12.0f}, {1.0f, 0.0f}}}, p, curves::kMirrorSnap);
            break;
        }
        case AppBrand::Sen: {
            pose.primary.pivot_x = 256.0f;
            pose.primary.pivot_y = 186.0f;
            pose.primary.scale_y = sample_piecewise<5>(
                {{{0.0f, 1.0f}, {0.26f, 0.11f}, {0.46f, 0.11f}, {0.82f, 1.05f}, {1.0f, 1.0f}}}, p, curves::kEaseInOut);
            pose.secondary.pivot_x = 256.0f;
            pose.secondary.pivot_y = 140.0f;
            pose.secondary.translate_y = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.30f, 4.5f}, {0.72f, -0.5f}, {1.0f, 0.0f}}}, p, curves::kEaseInOut);
            break;
        }
        case AppBrand::Neo: {
            pose.primary.pivot_x = 214.0f;
            pose.primary.pivot_y = 174.0f;
            pose.primary.rotate_deg = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.32f, 5.5f}, {0.68f, -1.0f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.primary.translate_y = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.32f, 2.0f}, {0.68f, 0.0f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            pose.secondary.pivot_x = 256.0f;
            pose.secondary.pivot_y = 282.0f;
            const float s = sample_piecewise<4>(
                {{{0.0f, 1.0f}, {0.36f, 1.045f}, {0.72f, 1.0f}, {1.0f, 1.0f}}}, p, curves::kSpiritClick);
            pose.secondary.scale_x = s;
            pose.secondary.scale_y = s;
            pose.secondary.translate_y = sample_piecewise<4>(
                {{{0.0f, 0.0f}, {0.36f, -3.0f}, {0.72f, 0.0f}, {1.0f, 0.0f}}}, p, curves::kSpiritClick);
            break;
        }
    }
    return pose;
}

std::array<SpiritClickPose, tokens::motion::kSpiritWinIconFrames>
sample_spirit_win_icon_frames(AppBrand brand, bool reduced_motion) noexcept {
    std::array<SpiritClickPose, tokens::motion::kSpiritWinIconFrames> frames{};
    const uint32_t dur = spirit_click_duration_ms(brand);
    for (uint32_t i = 0; i < tokens::motion::kSpiritWinIconFrames; ++i) {
        const uint32_t t = (dur * i) / (tokens::motion::kSpiritWinIconFrames - 1U);
        frames[i] = evaluate_spirit_click(brand, t, reduced_motion);
    }
    return frames;
}

SpiritClickController::SpiritClickController(AppBrand brand) noexcept : brand_(brand) {}

bool SpiritClickController::trigger(uint64_t now_ms, bool reduced_motion) noexcept {
    if (reduced_motion) {
        active_ = false;
        return false;
    }
    if (has_triggered_ &&
        (now_ms - last_trigger_ms_) < static_cast<uint64_t>(tokens::motion::kSpiritThrottleMs)) {
        return false;
    }
    active_ = true;
    start_ms_ = now_ms;
    last_trigger_ms_ = now_ms;
    has_triggered_ = true;
    return true;
}

SpiritClickPose SpiritClickController::advance(uint64_t now_ms, bool reduced_motion) noexcept {
    if (!active_ || reduced_motion) {
        active_ = false;
        return {};
    }
    const uint32_t dur = spirit_click_duration_ms(brand_);
    const uint64_t elapsed = now_ms >= start_ms_ ? (now_ms - start_ms_) : 0ULL;
    if (elapsed >= dur) {
        active_ = false;
        return {};
    }
    return evaluate_spirit_click(brand_, static_cast<uint32_t>(elapsed), false);
}

uint32_t SpiritClickController::current_win_frame_index(uint64_t now_ms) const noexcept {
    if (!active_) {
        return 0U;
    }
    const uint32_t dur = spirit_click_duration_ms(brand_);
    const uint64_t elapsed = now_ms >= start_ms_ ? (now_ms - start_ms_) : 0ULL;
    if (elapsed >= dur) {
        return 0U;
    }
    const uint64_t idx = (elapsed * (tokens::motion::kSpiritWinIconFrames - 1U)) / dur;
    return static_cast<uint32_t>(std::min<uint64_t>(idx, tokens::motion::kSpiritWinIconFrames - 1U));
}

} // namespace lux
