import Foundation

enum BankMath {
    static func make(_ year: Int, _ index: Int) -> Question {
        let group = index / 25
        let n = index % 25
        let a = n + 1
        let offset = year * 100 + 3 * n
        var topic = ""
        var prompt = ""
        var answer = 0
        var explanation = ""
        func set(_ t: String, _ p: String, _ v: Int, _ e: String) {
            topic = t; prompt = p; answer = v; explanation = e
        }
        switch year {
        case 2:
            switch group {
            case 0:
                let x = 125 + n * 17, y = 12 + n * 3
                set("Tambah", "\(x) + \(y) = ?", x+y, "Tambah \(x) dan \(y) untuk mendapat \(x+y).")
            case 1:
                let x = 450 + 11*n, y = 25 + 3*n
                set("Tolak", "\(x) − \(y) = ?", x-y, "Tolak \(y) daripada \(x) untuk mendapat \(x-y).")
            case 2:
                let x = 2 + n % 9, y = 2 + n / 9 + n % 7
                set("Darab", "\(x) × \(y) = ?", x*y, "\(x) kumpulan yang masing-masing ada \(y) bersamaan \(x*y).")
            case 3:
                let divisor = 2+n%9, quotient = 3+n
                set("Bahagi", "\(divisor*quotient) ÷ \(divisor) = ?", quotient, "\(divisor*quotient) dibahagi sama rata kepada \(divisor) kumpulan ialah \(quotient).")
            case 4:
                let x = 100 + 7*n, y = 45 + 2*n
                set("Wang", "Aina ada \(x) sen dan menerima \(y) sen lagi. Berapakah jumlah wang dalam sen?", x+y, "\(x) + \(y) = \(x+y) sen.")
            case 5:
                let h = 8+n%9, minutes = 5*(n/9+1)
                set("Masa", "Pada jam \(h):00, berapa minit selepas \(minutes) minit?", minutes, "Satu minit kekal satu minit; tempohnya ialah \(minutes) minit.")
                // Use a distinct, non-tautological time calculation below.
                let start = 10 + n
                set("Masa", "Aktiviti bermula minit ke-\(start) dan berakhir minit ke-\(start+5+n%6). Berapa minit tempohnya?", 5+n%6, "Tolak masa mula daripada masa akhir: \(start+5+n%6) − \(start) = \(5+n%6) minit.")
            case 6:
                let x = 20+4*n, y = 8+2*n
                set("Ukuran", "Pita A sepanjang \(x) cm dan pita B sepanjang \(y) cm. Berapa cm jumlah panjang?", x+y, "\(x) + \(y) = \(x+y) cm.")
            default:
                let denominator = [2,4,5,10][n%4], packs = (n/4+1)*denominator
                set("Pecahan", "Satu daripada \(denominator) bahagian sama besar daripada \(packs) biji guli ialah berapa biji?", packs/denominator, "\(packs) ÷ \(denominator) = \(packs/denominator) biji.")
            }
        case 4:
            switch group {
            case 0:
                let x=12500+91*n,y=2100+37*n
                set("Tambah", "\(x) + \(y) = ?", x+y, "Hasil tambah ialah \(x+y).")
            case 1:
                let x=45000+103*n,y=6200+29*n
                set("Tolak", "\(x) − \(y) = ?", x-y, "Hasil tolak ialah \(x-y).")
            case 2:
                let x=120+n*13,y=4+n%8
                set("Darab", "\(x) × \(y) = ?", x*y, "Darab \(x) dengan \(y) untuk mendapat \(x*y).")
            case 3:
                let divisor=3+n%8, quotient=70+11*n
                set("Bahagi", "\(divisor*quotient) ÷ \(divisor) = ?", quotient, "Semak dengan \(quotient) × \(divisor) = \(divisor*quotient).")
            case 4:
                let denominator=[2,4,5,10][n%4], packs=(n+12)*denominator
                set("Pecahan", "Berapakah 1/\(denominator) daripada \(packs)?", packs/denominator, "\(packs) ÷ \(denominator) = \(packs/denominator).")
            case 5:
                let x=120+n*7, y=33+n*4
                set("Wang", "Harga sebuah beg ialah RM\(x) dan sebuah buku RM\(y). Berapakah jumlah dalam RM?", x+y, "RM\(x) + RM\(y) = RM\(x+y).")
            case 6:
                let x=45+8*n, y=12+3*n
                set("Ukuran", "Sebuah tali \(x) cm dipotong \(y) cm. Berapakah baki tali dalam cm?", x-y, "\(x) − \(y) = \(x-y) cm.")
            default:
                let x=140+10*n,y=25+2*n
                set("Masa", "Perjalanan mengambil \(x) minit dan rehat \(y) minit. Berapa minit keseluruhannya?", x+y, "\(x) + \(y) = \(x+y) minit.")
            }
        default:
            switch group {
            case 0:
                let x=2500+75*n,y=210+7*n
                set("Nombor", "\(x) + \(y) − 100 = ?", x+y-100, "Tambah kemudian tolak 100 untuk mendapat \(x+y-100).")
            case 1:
                let x=25+n*3,y=5+n%7
                set("Peratus", "Berapakah \(y)% daripada \(x*100)?", x*y, "\(x*100) × \(y)/100 = \(x*y).")
            case 2:
                let x=10+n*2,y=3+n%9
                set("Nisbah", "Nisbah A:B ialah 2:\(y). Jika A = \(2*x), berapakah B?", x*y, "Satu bahagian ialah \(x); B = \(y) × \(x) = \(x*y).")
            case 3:
                let x=20+5*n, d=2+n%8
                set("Purata", "Purata bagi \(x-d), \(x) dan \(x+d) ialah?", x, "Jumlah tiga nombor ialah \(3*x). Bahagi dengan 3 = \(x).")
            case 4:
                let speed=12+n*2, hours=2+n%6
                set("Kelajuan", "Kenderaan bergerak pada \(speed) km/j selama \(hours) jam. Berapakah jarak (km)?", speed*hours, "Jarak = kelajuan × masa = \(speed*hours) km.")
            case 5:
                let length=5+n, width=3+n%7
                set("Luas", "Segi empat tepat panjang \(length) cm dan lebar \(width) cm. Berapa luas (cm²)?", length*width, "Luas = \(length) × \(width) = \(length*width) cm².")
            case 6:
                let rate=15+n*2, days=4+n%5
                set("Wang", "Simpanan RM\(rate) sehari selama \(days) hari berjumlah berapa RM?", rate*days, "RM\(rate) × \(days) = RM\(rate*days).")
            default:
                let n1=30+4*n,n2=12+n%9
                set("Isi padu", "Bekas A mengandungi \(n1) mL dan bekas B \(n2) mL. Berapakah jumlah isi padu (mL)?", n1+n2, "\(n1) + \(n2) = \(n1+n2) mL.")
            }
        }
        return Bank.number(year, index, topic, prompt, answer, explanation)
    }
}
