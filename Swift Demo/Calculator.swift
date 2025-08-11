//
//  Calculator.swift
//  Swift Demo
//
//  Created by ByteDance on 2025/8/11.
//

import UIKit

// 扩展UIColor，生成深色版本
extension UIColor {
    func darker(by percentage: CGFloat = 0.3) -> UIColor {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        if getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) {
            return UIColor(hue: hue, saturation: saturation, brightness: brightness * (1 - percentage), alpha: alpha)
        }
        return self
    }
}

typealias CalculateResult = (Int, Double, Bool, Bool)

class NumberCell: UICollectionViewCell {
    static let reuseIdentifier = "NumberCell"
    
    private let numberLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .systemFont(ofSize: 24, weight: .heavy)
        label.textAlignment = .center
        return label
    }()
    
    // 定义正常和选中状态的颜色
    private let normalColor = UIColor.systemBlue
    private let selectedColor = UIColor.systemBlue.darker() // 深色版本
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupView() {
        contentView.backgroundColor = .systemBlue
        
        contentView.addSubview(numberLabel)
        numberLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            numberLabel.topAnchor.constraint(equalTo: contentView.topAnchor),
            numberLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            numberLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            numberLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        
        contentView.backgroundColor = normalColor
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        contentView.layer.cornerRadius = contentView.bounds.width / 2
        contentView.clipsToBounds = true
        contentView.layer.borderWidth = 2
        contentView.layer.borderColor = UIColor.white.cgColor
    }
    
    // 可选：添加高亮状态（手指按下时）
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.4) {
                let scale: CGFloat = self.isHighlighted ? 0.95 : 1.0
                self.transform = CGAffineTransform(scaleX: scale, y: scale)
                self.contentView.backgroundColor = self.isHighlighted ? self.selectedColor : self.normalColor
            }
        }
    }
    
    func configure(with str: String) {
        numberLabel.text = "\(str)"
    }
}

class CalculatorViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private let numbers: [String] = [
        "➕", "➖", "✖️", "➗",
        "7", "8", "9", "%",
        "4", "5", "6", "AC",
        "1", "2", "3", ".",
        "0", "(", ")", "🟰"
    ]
    private let background: UIView
    private let display: UILabel
    private let collectionView: UICollectionView
    
    private var currentDisplayText = "0"
    private var isNewNumber = true

    init() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        
        // 修正：移除frame设置，稍后在viewDidLoad中设置约束
        display = UILabel()
        display.backgroundColor = .systemGray6
        display.textAlignment = .right
        display.font = .systemFont(ofSize: 48, weight: .light)
        display.text = "0"
        display.textColor = .label
        display.layer.cornerRadius = 20 // 固定圆角半径
        display.layer.masksToBounds = true // 启用圆角裁剪
        
        background = UIView()
        background.backgroundColor = .systemBackground
        
        super.init(nibName: nil, bundle: nil)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(NumberCell.self, forCellWithReuseIdentifier: NumberCell.reuseIdentifier)
        collectionView.backgroundColor = .systemBackground
        
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        // 添加所有子视图到视图层次结构
        view.addSubview(background)
        view.addSubview(display)
        view.addSubview(collectionView)
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        background.translatesAutoresizingMaskIntoConstraints = false
        display.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            // 背景视图约束
            background.topAnchor.constraint(equalTo: view.topAnchor),
            background.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            background.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // 集合视图约束 - 固定在底部
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            collectionView.heightAnchor.constraint(equalToConstant: 550), // 给collectionView一个固定高度
            
            // 显示屏约束 - 填充剩余空间
            display.heightAnchor.constraint(equalToConstant: 120),
            display.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            display.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            display.bottomAnchor.constraint(equalTo: collectionView.topAnchor, constant: -20)
        ])
    }

    // MARK: - UICollectionViewDataSource

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return numbers.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: NumberCell.reuseIdentifier, for: indexPath) as! NumberCell
        cell.configure(with: numbers[indexPath.item])
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let selectedCell = numbers[indexPath.item]
        handleButtonTap(selectedCell)
        
    }

    // MARK: - UICollectionViewDelegateFlowLayout

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let totalSpacing = 8 * 3 + 16 * 2 // 4 columns: 3 spaces + 2 insets
        let width = (collectionView.bounds.width - CGFloat(totalSpacing)) / 4
        return CGSize(width: width, height: width)
    }
    
    private func handleButtonTap(_ button: String) {
        switch button {
        case "AC":
            // 清空显示
            currentDisplayText = "0"
            isNewNumber = true
            updateDisplay()
            
        case "🟰":
            // 等号按钮 - 这里可以添加计算逻辑
            // 目前只是简单显示
            var index = 0
            let cleanExpression = currentDisplayText.replacingOccurrences(of: " ", with: "")
            let ret = Calculate(cleanExpression, &index)
            if !ret.2 {
                currentDisplayText = "\(ret.0)"
            } else {
                currentDisplayText = "\(ret.1)"
            }
            updateDisplay()
        case "➕", "➖", "✖️", "➗", "%":
            // 运算符按钮
            currentDisplayText += "\(button)"
            isNewNumber = false
            updateDisplay()
            
        case ".":
            // 小数点
            if !currentDisplayText.contains(".") {
                if isNewNumber {
                    currentDisplayText = "0."
                } else {
                    currentDisplayText += "."
                }
                isNewNumber = false
                updateDisplay()
            }
            
        case "(", ")":
            // 括号
            if isNewNumber && currentDisplayText == "0" {
                currentDisplayText = button
            } else {
                currentDisplayText += button
            }
            isNewNumber = false
            updateDisplay()
            
        case "0", "1", "2", "3", "4", "5", "6", "7", "8", "9":
            // 数字按钮
            if isNewNumber || currentDisplayText == "0" {
                currentDisplayText = button
                isNewNumber = false
            } else {
                currentDisplayText += button
            }
            updateDisplay()
            
        default:
            break
        }
    }
    
    private func updateDisplay() {
        // 添加右边距的方法：在文本后添加空格
        display.text = currentDisplayText + "  "
        
        // 或者使用 NSAttributedString 方法（更精确）
        updateDisplayWithPadding()
    }
    
    private func updateDisplayWithPadding() {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .right
        paragraphStyle.tailIndent = -15 // 右边距 15pt
        
        let attributedText = NSAttributedString(
            string: currentDisplayText,
            attributes: [
                .font: UIFont.systemFont(ofSize: 48, weight: .light),
                .foregroundColor: UIColor.label,
                .paragraphStyle: paragraphStyle
            ]
        )
        
        display.attributedText = attributedText
    }
    
    private func GetNumber(_ input: String, _ index: inout Int) -> CalculateResult {
        var curNumber: CalculateResult = (0, 0, false, true)
        var intInc = 1
        var floatInc = 0.1
        var isFloat = false
        while index < input.count {
            let ch = input[input.index(input.startIndex, offsetBy: index)]
            switch ch {
            case "0", "1", "2", "3", "4", "5", "6", "7", "8", "9":
                if isFloat {
                    curNumber.1 += Double(String(ch))! * floatInc
                    floatInc *= 0.1
                } else {
                    curNumber.0 = curNumber.0 * intInc + Int(String(ch))!
                    intInc *= 10
                }
            case "." :
                isFloat = true
            default:
                return curNumber
            }
            index += 1
        }
        if isFloat {
            curNumber.1 += Double(curNumber.0)
            curNumber.2 = true
        }
        return curNumber
    }
    
    private func Calculate(_ input: String, _ index: inout Int) -> CalculateResult {
        var prevNumber: CalculateResult = (0, 0, false, true)
        var prevInit = false
        if input[input.index(input.startIndex, offsetBy: index)] == "(" {
            index += 1
            prevNumber = Calculate(input, &index)
            prevInit = true
        }
        
        var curNumber: CalculateResult = (0, 0, false, true)

        while  index < input.count && input[input.index(input.startIndex, offsetBy: index)] != ")"{
            if (!prevInit) {
                prevNumber = GetNumber(input, &index)
                prevInit = true
            }
            let ch = input[input.index(input.startIndex, offsetBy: index)]
            index += 1
            switch ch {
            case "➕":
                curNumber = GetNumber(input, &index)
                if !curNumber.2 && !prevNumber.2 {
                    prevNumber.0 = curNumber.0 + prevNumber.0
                } else {
                    if !curNumber.2 {
                        curNumber.1 = Double(curNumber.0)
                    }
                    if !prevNumber.2 {
                        prevNumber.1 = Double(prevNumber.0)
                    }
                    prevNumber.1 = prevNumber.1 + prevNumber.1
                    prevNumber.2 = true
                }
            case "➖":
                curNumber = GetNumber(input, &index)
                if !curNumber.2 && !prevNumber.2 {
                    prevNumber.0 = prevNumber.0 - curNumber.0
                } else {
                    if !curNumber.2 {
                        curNumber.1 = Double(curNumber.0)
                    }
                    if !prevNumber.2 {
                        prevNumber.1 = Double(prevNumber.0)
                    }
                    prevNumber.1 = prevNumber.1 - curNumber.1
                    prevNumber.2 = true
                }
            case "✖️":
                curNumber = GetNumber(input, &index)
                if !curNumber.2 && !prevNumber.2 {
                    prevNumber.0 = curNumber.0 * prevNumber.0
                } else {
                    if !curNumber.2 {
                        curNumber.1 = Double(curNumber.0)
                    }
                    if !prevNumber.2 {
                        prevNumber.1 = Double(prevNumber.0)
                    }
                    prevNumber.1 = prevNumber.1 * prevNumber.1
                    prevNumber.2 = true
                }
            case "➗":
                curNumber = GetNumber(input, &index)
                if !curNumber.2 {
                    curNumber.1 = Double(curNumber.0)
                }
                if !prevNumber.2 {
                    prevNumber.1 = Double(prevNumber.0)
                }
                prevNumber.1 = prevNumber.1 / prevNumber.1
                prevNumber.2 = true
            default:
                return (0, 0, false, false)
            }

        }
        if index < input.count {
            index += 1
        }
        return prevNumber
    }
}

