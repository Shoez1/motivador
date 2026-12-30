import Foundation

struct Phrase: Codable, Identifiable, Equatable {
    let remoteId: String
    let texto: String
    let autor: String
    let tipo: String
    let periodo: String
    let receivedAt: Date
    let localDate: String
    var notifiedAt: Date?

    var id: String {
        "\(remoteId)|\(periodo)|\(localDate)"
    }

    var displayAuthor: String {
        autor.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var typeLabel: String {
        switch tipo {
        case "historica":
            return "Clássica"
        case "ia":
            return "IA"
        case "local":
            return "Local"
        default:
            return tipo
        }
    }
}

struct PhraseDTO: Codable {
    let id: String
    let texto: String
    let autor: String
    let tipo: String
}

extension Phrase {
    init(dto: PhraseDTO, periodo: String, localDate: String) {
        self.init(
            remoteId: dto.id,
            texto: dto.texto,
            autor: dto.autor,
            tipo: dto.tipo,
            periodo: periodo,
            receivedAt: Date(),
            localDate: localDate,
            notifiedAt: nil
        )
    }
}
