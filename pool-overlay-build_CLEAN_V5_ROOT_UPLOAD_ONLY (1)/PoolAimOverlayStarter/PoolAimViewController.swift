import UIKit

final class PoolAimViewController: UIViewController {
    private let tableView = DemoPoolTableView()
    private let menuView = AimMenuView()
    private let solver = ShotSolver()
    private var settings = AimSettings()
    private var aimPoint = CGPoint(x: 760, y: 210)

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
    override var prefersStatusBarHidden: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.03, green: 0.06, blue: 0.11, alpha: 1.0)
        setupTable()
        setupMenu()
        updatePrediction()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutInterface()
        updatePrediction()
    }

    private func setupTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tableView.addGestureRecognizer(pan)
        tableView.addGestureRecognizer(tap)
    }

    private func setupMenu() {
        menuView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(menuView)
        menuView.onChanged = { [weak self] newSettings in
            self?.settings = newSettings
            self?.updatePrediction()
        }
        menuView.onClear = { [weak self] in
            self?.tableView.prediction = nil
        }
        menuView.settings = settings
    }

    private func layoutInterface() {
        let safe = view.safeAreaInsets
        let total = view.bounds.inset(by: safe)
        let tableWidth = total.width * 0.66
        let tableHeight = min(total.height * 0.78, tableWidth * 0.50)
        let tableFrame = CGRect(x: total.minX + 20,
                                y: total.midY - tableHeight / 2,
                                width: tableWidth,
                                height: tableHeight)
        tableView.frame = tableFrame

        let menuWidth = max(310, total.width - tableFrame.maxX - 34)
        menuView.frame = CGRect(x: tableFrame.maxX + 16,
                                y: total.minY + 16,
                                width: menuWidth,
                                height: total.height - 32)
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        aimPoint = gesture.location(in: tableView)
        updatePrediction()
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        aimPoint = gesture.location(in: tableView)
        updatePrediction()
    }

    private func updatePrediction() {
        let snapshot = tableView.currentSnapshot()
        let cue = snapshot.cueBall
        let aim = CGPoint(x: aimPoint.x - cue.x, y: aimPoint.y - cue.y)
        tableView.aimPoint = aimPoint
        tableView.settings = settings
        tableView.prediction = solver.solve(snapshot: snapshot, aimDirection: aim, settings: settings)
    }
}
