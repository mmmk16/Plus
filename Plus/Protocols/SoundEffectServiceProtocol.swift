/// 効果音を鳴らすインターフェース。
protocol SoundEffectServiceProtocol {
    /// 効果音を頭から鳴らす。鳴らせなくても何も起きない。
    func play(_ effect: SoundEffect)
}
