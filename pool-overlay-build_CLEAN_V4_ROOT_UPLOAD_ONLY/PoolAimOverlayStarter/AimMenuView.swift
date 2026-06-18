import UIKit

final class AimMenuView: UIView {
    var onChanged: ((AimSettings) -> Void)?
    var onClear: (() -> Void)?

    var settings = AimSettings() {
        didSet { refreshControls() }
    }

    private let titleLabel = UILabel()
    private let closeLabel = UILabel()
    private let stack = UIStackView()
    private let pocketLabel = UILabel()
    private let lengthLabel = UILabel()
    private let cueBounceLabel = UILabel()
    private let objectBounceLabel = UILabel()
    private var switches: [String: UISwitch] = [:]
    private let lengthSlider = UISlider()

    override init(frame: CGRect) {
        super.init(frame: frame)
        buildUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        buildUI()
    }

    private func buildUI() {
        backgroundColor = UIColor(white: 0.02, alpha: 0.82)
        layer.cornerRadius = 16
        layer.borderWidth = 1
        layer.borderColor = UIColor(white: 1, alpha: 0.22).cgColor

        titleLabel.text = "Aim Trainer Overlay"
        titleLabel.textColor = .white
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)

        closeLabel.text = "×"
        closeLabel.textColor = .white
        closeLabel.font = UIFont.boldSystemFont(ofSize: 26)
        closeLabel.textAlignment = .right

        let header = UIStackView(arrangedSubviews: [titleLabel, closeLabel])
        header.axis = .horizontal
        header.alignment = .center
        header.distribution = .fill
        header.spacing = 8

        stack.axis = .vertical
        stack.spacing = 9
        stack.alignment = .fill
        stack.distribution = .fill

        addSubview(header)
        addSubview(stack)
        header.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            header.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            header.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            stack.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -14)
        ])

        addSwitchRow(title: "Enable Lines", key: "enableLines")
        addSwitchRow(title: "Keep Line", key: "keepLine")
        addSwitchRow(title: "Manual Choose Pocket", key: "manualPocket")
        addSeparator()
        pocketLabel.textColor = .white
        pocketLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        stack.addArrangedSubview(pocketLabel)
        addButtonRow(left: "Pocket -", right: "Pocket +", leftAction: #selector(pocketMinus), rightAction: #selector(pocketPlus))
        addSeparator()
        addSwitchRow(title: "Cue Ball Path", key: "showCuePath")
        addSwitchRow(title: "Object Ball Path", key: "showObjectPath")
        addSwitchRow(title: "Cue After Hit", key: "showCueAfterHit")
        addSwitchRow(title: "Ghost Ball", key: "showGhostBall")
        addSwitchRow(title: "Landing Pointers", key: "showLandingPointers")
        addSwitchRow(title: "Calibration Box", key: "showCalibrationBox")
        addSeparator()

        lengthLabel.textColor = .white
        lengthLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        stack.addArrangedSubview(lengthLabel)
        lengthSlider.minimumValue = 250
        lengthSlider.maximumValue = 1400
        lengthSlider.addTarget(self, action: #selector(lengthChanged), for: .valueChanged)
        stack.addArrangedSubview(lengthSlider)

        cueBounceLabel.textColor = .white
        objectBounceLabel.textColor = .white
        stack.addArrangedSubview(cueBounceLabel)
        addButtonRow(left: "Cue -", right: "Cue +", leftAction: #selector(cueBounceMinus), rightAction: #selector(cueBouncePlus))
        stack.addArrangedSubview(objectBounceLabel)
        addButtonRow(left: "Object -", right: "Object +", leftAction: #selector(objectBounceMinus), rightAction: #selector(objectBouncePlus))

        let clear = UIButton(type: .system)
        clear.setTitle("Clear Lines", for: .normal)
        clear.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        clear.backgroundColor = UIColor.systemRed.withAlphaComponent(0.18)
        clear.layer.cornerRadius = 10
        clear.contentEdgeInsets = UIEdgeInsets(top: 9, left: 10, bottom: 9, right: 10)
        clear.addTarget(self, action: #selector(clearTapped), for: .touchUpInside)
        stack.addArrangedSubview(clear)

        refreshControls()
    }

    private func addSwitchRow(title: String, key: String) {
        let label = UILabel()
        label.text = title
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        let control = UISwitch()
        control.addTarget(self, action: #selector(switchChanged(_:)), for: .valueChanged)
        switches[key] = control

        let row = UIStackView(arrangedSubviews: [label, control])
        row.axis = .horizontal
        row.alignment = .center
        row.distribution = .equalSpacing
        stack.addArrangedSubview(row)
    }

    private func addButtonRow(left: String, right: String, leftAction: Selector, rightAction: Selector) {
        let leftButton = menuButton(title: left, action: leftAction)
        let rightButton = menuButton(title: right, action: rightAction)
        let row = UIStackView(arrangedSubviews: [leftButton, rightButton])
        row.axis = .horizontal
        row.spacing = 10
        row.distribution = .fillEqually
        stack.addArrangedSubview(row)
    }

    private func menuButton(title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        button.layer.cornerRadius = 9
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    private func addSeparator() {
        let line = UIView()
        line.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        line.heightAnchor.constraint(equalToConstant: 1).isActive = true
        stack.addArrangedSubview(line)
    }

    private func refreshControls() {
        switches["enableLines"]?.isOn = settings.enableLines
        switches["keepLine"]?.isOn = settings.keepLine
        switches["manualPocket"]?.isOn = settings.manualPocket
        switches["showCuePath"]?.isOn = settings.showCuePath
        switches["showObjectPath"]?.isOn = settings.showObjectPath
        switches["showCueAfterHit"]?.isOn = settings.showCueAfterHit
        switches["showGhostBall"]?.isOn = settings.showGhostBall
        switches["showLandingPointers"]?.isOn = settings.showLandingPointers
        switches["showCalibrationBox"]?.isOn = settings.showCalibrationBox
        lengthSlider.value = Float(settings.lineLength)
        pocketLabel.text = "Pocket Target: \(pocketName(settings.selectedPocketIndex))"
        lengthLabel.text = "Line Length: \(Int(settings.lineLength))"
        cueBounceLabel.text = "Cue Bounces: \(settings.cueBounces)"
        objectBounceLabel.text = "Object Bounces: \(settings.objectBounces)"
    }

    @objc private func switchChanged(_ sender: UISwitch) {
        for (key, control) in switches where control == sender {
            switch key {
            case "enableLines": settings.enableLines = sender.isOn
            case "keepLine": settings.keepLine = sender.isOn
            case "manualPocket": settings.manualPocket = sender.isOn
            case "showCuePath": settings.showCuePath = sender.isOn
            case "showObjectPath": settings.showObjectPath = sender.isOn
            case "showCueAfterHit": settings.showCueAfterHit = sender.isOn
            case "showGhostBall": settings.showGhostBall = sender.isOn
            case "showLandingPointers": settings.showLandingPointers = sender.isOn
            case "showCalibrationBox": settings.showCalibrationBox = sender.isOn
            default: break
            }
        }
        refreshControls()
        onChanged?(settings)
    }

    @objc private func lengthChanged() {
        settings.lineLength = CGFloat(lengthSlider.value)
        refreshControls()
        onChanged?(settings)
    }

    @objc private func pocketMinus() {
        settings.selectedPocketIndex = (settings.selectedPocketIndex + 5) % 6
        refreshControls()
        onChanged?(settings)
    }

    @objc private func pocketPlus() {
        settings.selectedPocketIndex = (settings.selectedPocketIndex + 1) % 6
        refreshControls()
        onChanged?(settings)
    }

    @objc private func cueBounceMinus() {
        settings.cueBounces = max(0, settings.cueBounces - 1)
        refreshControls()
        onChanged?(settings)
    }

    @objc private func cueBouncePlus() {
        settings.cueBounces = min(6, settings.cueBounces + 1)
        refreshControls()
        onChanged?(settings)
    }

    @objc private func objectBounceMinus() {
        settings.objectBounces = max(0, settings.objectBounces - 1)
        refreshControls()
        onChanged?(settings)
    }

    @objc private func objectBouncePlus() {
        settings.objectBounces = min(6, settings.objectBounces + 1)
        refreshControls()
        onChanged?(settings)
    }

    @objc private func clearTapped() {
        onClear?()
    }

    private func pocketName(_ index: Int) -> String {
        switch index % 6 {
        case 0: return "Top Left"
        case 1: return "Top Middle"
        case 2: return "Top Right"
        case 3: return "Bottom Left"
        case 4: return "Bottom Middle"
        default: return "Bottom Right"
        }
    }
}
